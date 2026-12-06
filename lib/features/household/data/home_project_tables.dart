import 'package:drift/drift.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/features/tasks/data/task_tables.dart';

/// Where a home project stands: the board's columns, in order. [wire] is
/// the stored value.
enum ProjectStatus {
  idea('idea', 'Idea'),
  planned('planned', 'Planned'),
  inProgress('in_progress', 'In progress'),
  onHold('on_hold', 'On hold'),
  done('done', 'Done');

  const ProjectStatus(this.wire, this.label);

  final String wire;
  final String label;
}

String _projectStatusWire(ProjectStatus s) => s.wire;

const projectStatusConverter = WireEnumConverter<ProjectStatus>(
  ProjectStatus.values,
  _projectStatusWire,
);

/// What a project photo shows.
enum PhotoLabel {
  before('before', 'Before'),
  after('after', 'After'),
  other('other', 'Photo');

  const PhotoLabel(this.wire, this.label);

  final String wire;
  final String label;
}

String _photoLabelWire(PhotoLabel l) => l.wire;

const photoLabelConverter = WireEnumConverter<PhotoLabel>(PhotoLabel.values, _photoLabelWire);

/// Home projects (the server's `home_projects` collection). Their tasks are
/// ordinary tasks with `projectId` and section "home".
@DataClassName('HomeProjectRecord')
class HomeProjects extends Table with OwnedRecord {
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// The room or area: "Kitchen", "Yard".
  TextColumn get area => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get priority =>
      text().map(priorityConverter).withDefault(Constant(TaskPriority.none.wire))();

  /// The budget estimate in whole cents; null for none.
  IntColumn get budgetCents => integer().nullable()();
  TextColumn get startDate => text().map(const LocalDateConverter()).nullable()();
  TextColumn get targetDate => text().map(const LocalDateConverter()).nullable()();
  TextColumn get status =>
      text().map(projectStatusConverter).withDefault(Constant(ProjectStatus.idea.wire))();
  TextColumn get notes => text().nullable()();

  /// The materials list in Lists (type home projects), once made.
  TextColumn get materialsListId => text().nullable()();

  /// Order within its board column.
  RealColumn get sortOrder => real().withDefault(const Constant(0))();
}

/// Photos of a project (the server's `project_photos` collection).
@DataClassName('ProjectPhotoRecord')
class ProjectPhotos extends Table with OwnedRecord {
  TextColumn get projectId => text()();
  TextColumn get label =>
      text().map(photoLabelConverter).withDefault(Constant(PhotoLabel.other.wire))();
  TextColumn get caption => text().nullable()();

  /// The file's name as picked.
  TextColumn get name => text()();
  TextColumn get mimeType => text().nullable()();
  IntColumn get size => integer().nullable()();

  /// The server's file name ('' until uploaded).
  TextColumn get file => text().withDefault(const Constant(''))();
}
