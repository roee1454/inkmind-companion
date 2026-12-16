// What the projects screens need from the server, free of the generated DTOs. Stages, kinds and statuses keep the
// server's own strings (`in_progress`, `session`, `confirmed`); the format helpers turn them into Hebrew.

/// The server's funnel, in order. A project is always on exactly one of these (or "lost").
const projectFunnel = ['inquiry', 'consultation_scheduled', 'consultation_done', 'quoted', 'booked', 'in_progress', 'completed'];

/// A session or touch-up that has started and still has to be closed with a final price.
class AwaitingClose {
  const AwaitingClose({required this.appointmentId, required this.kind, required this.start, this.sessionNumber});
  final String appointmentId;
  final String kind;
  final DateTime start;

  /// Null for a touch-up, which is not counted among the sessions.
  final int? sessionNumber;
}

/// One row of the leads board: a project, who it is for and where it stands.
class ProjectRow {
  const ProjectRow({
    required this.projectId,
    required this.title,
    required this.stage,
    required this.customerId,
    required this.customerPhone,
    required this.sessionsDone,
    required this.due,
    required this.credit,
    this.stageChangedAt,
    this.customerName,
    this.source,
    this.conversationId,
    this.staffId,
    this.staffName,
    this.quoteMin,
    this.quoteMax,
    this.nextAppointmentAt,
    this.awaitingClose,
    this.estimatedSessions,
    this.lastSessionAt,
    this.lostReason,
    this.lostNote,
  });

  final String projectId;
  final String title;
  final String stage;
  final DateTime? stageChangedAt;
  final String customerId;
  final String? customerName;
  final String customerPhone;
  final String? source;
  final String? conversationId;
  final String? staffId;
  final String? staffName;
  final int? quoteMin;
  final int? quoteMax;
  final DateTime? nextAppointmentAt;

  /// The oldest started session nobody has closed, when the viewer may close it. The next appointment only looks ahead.
  final AwaitingClose? awaitingClose;
  final int sessionsDone;
  final int? estimatedSessions;
  final DateTime? lastSessionAt;
  final String? lostReason;
  final String? lostNote;
  final int due;
  final int credit;

  /// Completed or lost: nothing more is expected to happen on it.
  bool get closed => stage == 'completed' || stage == 'lost';
}

/// A customer who talked to the bot but never asked to book.
class LeadRow {
  const LeadRow({required this.customerId, required this.phone, required this.updatedAt, this.name, this.source, this.conversationId});
  final String customerId;
  final String? name;
  final String phone;
  final String? source;
  final String? conversationId;
  final DateTime updatedAt;
}

class ProjectBoard {
  const ProjectBoard({required this.projects, required this.leads});
  final List<ProjectRow> projects;
  final List<LeadRow> leads;
}

/// An appointment on the project's timeline. [sessionNumber] is null for consultations, touch-ups and cancelled ones.
class ProjectAppt {
  const ProjectAppt({required this.id, required this.kind, required this.status, required this.start, this.sessionNumber, this.sessionCount = 0});
  final String id;
  final String kind;
  final String status;
  final DateTime start;
  final int? sessionNumber;
  final int sessionCount;

  /// A confirmed session or touch-up whose start has passed: it happened, and waits for its final price.
  bool awaitingClose([DateTime? now]) => status == 'confirmed' && kind != 'consultation' && !start.isAfter(now ?? DateTime.now());
}

/// An appointment of the same customer that sits in another project and could move here.
class AttachableAppt {
  const AttachableAppt({required this.id, required this.kind, required this.status, required this.start, required this.projectTitle});
  final String id;
  final String kind;
  final String status;
  final DateTime start;
  final String projectTitle;
}

class OtherProject {
  const OtherProject({required this.id, required this.title, required this.stage});
  final String id;
  final String title;
  final String stage;
}

class Reschedule {
  const Reschedule({required this.appointmentId, required this.actor, required this.at, this.from, this.to});
  final String appointmentId;
  final DateTime? from;
  final DateTime? to;
  final String actor;
  final DateTime at;
}

/// `GET /projects/:id`.
class ProjectDetail {
  const ProjectDetail({
    required this.id,
    required this.title,
    required this.stage,
    required this.customerId,
    required this.customerPhone,
    required this.canManage,
    required this.timeline,
    required this.otherProjects,
    required this.attachable,
    required this.reschedules,
    this.customerName,
    this.stageChangedAt,
    this.lostReason,
    this.lostNote,
    this.quoteMin,
    this.quoteMax,
    this.estimatedSessions,
    this.primaryStaffId,
    this.inspiration = const [],
    this.receipts = const [],
  });

  final String id;
  final String title;
  final String stage;
  final DateTime? stageChangedAt;
  final String? lostReason;
  final String? lostNote;
  final int? quoteMin;
  final int? quoteMax;
  final int? estimatedSessions;
  final String customerId;
  final String? customerName;
  final String customerPhone;

  /// The viewer may edit it: owners and admins always, an artist for their own and unassigned projects.
  final bool canManage;
  /// Newest first.
  final List<ProjectAppt> timeline;
  final List<OtherProject> otherProjects;
  final List<AttachableAppt> attachable;
  final String? primaryStaffId;
  /// Newest first.
  final List<Reschedule> reschedules;

  /// The customer's inspiration pictures for the piece, in the order they came (BC-072).
  final List<ProjectFile> inspiration;

  /// The payment receipts the customer sent for the project.
  final List<ProjectFile> receipts;

  bool get closed => stage == 'completed' || stage == 'lost';
}

class FinanceAppt {
  const FinanceAppt({required this.id, required this.kind, required this.status, required this.start, required this.chargeWaived, this.finalPrice});
  final String id;
  final String kind;
  final String status;
  final DateTime start;
  final int? finalPrice;
  final bool chargeWaived;
}

class FinancePayment {
  const FinancePayment({required this.id, required this.kind, required this.method, required this.amount, required this.status, this.appointmentId, this.receivedAt});
  final String id;
  final String? appointmentId;
  final String kind;
  final String method;
  final int amount;
  final String status;
  final DateTime? receivedAt;
}

/// `GET /projects/:id/finance`. Only verified payments count in [paid]; [due] is never negative.
class ProjectFinance {
  const ProjectFinance({
    required this.billed,
    required this.paid,
    required this.refunded,
    required this.due,
    required this.credit,
    required this.appointments,
    required this.payments,
    required this.depositApplication,
  });
  final int billed;
  final int paid;
  final int refunded;
  final int due;
  final int credit;
  final List<FinanceAppt> appointments;
  final List<FinancePayment> payments;

  /// Where a deposit goes: `first_session`, `each_session`, ...
  final String depositApplication;

  bool get hasMoney => billed > 0 || paid > 0 || refunded > 0 || payments.isNotEmpty;
}

/// The edit form. A null amount or estimate means "leave as it is": the server's client cannot send an empty one.
class ProjectEdit {
  const ProjectEdit({this.title, this.quoteMin, this.quoteMax, this.estimatedSessions});
  final String? title;
  final int? quoteMin;
  final int? quoteMax;
  final int? estimatedSessions;
}

/// A file the customer sent for a project: links to show it and to save it under its name.
class ProjectFile {
  const ProjectFile({
    required this.url,
    required this.downloadUrl,
    required this.name,
    this.mime,
    this.width,
    this.height,
    this.receivedAt,
    this.payment,
  });

  final String url;
  final String downloadUrl;
  final String name;
  final String? mime;
  final int? width;
  final int? height;
  final DateTime? receivedAt;

  /// For a receipt from the ledger: what it was sent for and where it stands.
  final ProjectFilePayment? payment;

  /// Drawn as a picture; anything else (a PDF receipt) opens outside the app.
  bool get isPicture {
    final m = mime;
    if (m != null) return m.startsWith('image/');
    final ext = name.split('.').last.toLowerCase();
    return const {'jpg', 'jpeg', 'png', 'gif', 'webp', 'heic'}.contains(ext);
  }
}

class ProjectFilePayment {
  const ProjectFilePayment({required this.kind, required this.status, required this.amount});
  final String kind;
  final String status;
  final int amount;
}
