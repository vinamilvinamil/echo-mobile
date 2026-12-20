class AddResult {
  const AddResult({required this.userVideoId, this.jobId, this.status});
  final String userVideoId;
  final String? jobId;
  final String? status;
}

class JobStep {
  const JobStep({required this.key, required this.status});
  final String key;
  final String status;
}

class JobStatus {
  const JobStatus({
    required this.jobId,
    required this.status,
    required this.steps,
    this.userVideoId,
    this.errorCode,
    this.errorMessage,
    this.retryable = false,
  });
  final String jobId;
  final String status; // running | done | failed
  final List<JobStep> steps;
  final String? userVideoId;
  final String? errorCode;
  final String? errorMessage;
  final bool retryable;

  bool get isTerminal => status == 'done' || status == 'failed';
}
