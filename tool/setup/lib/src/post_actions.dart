/// Choices for what the wizard does after it has edited the files: Git and the first setup run.
class PostActions {
  const PostActions({this.gitRemote, this.freshGit = false, this.runSetup});

  /// The URL for `origin` of the new project.
  final String? gitRemote;

  /// Start with a clean Git history instead of the template's.
  final bool freshGit;

  /// Run the first setup (install the SDK, bootstrap, generate code, doctor). Asked when null.
  final bool? runSetup;
}
