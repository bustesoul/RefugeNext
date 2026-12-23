/// The fork's own distribution channel.
///
/// Upstream's update manifest, download links and release page all hand out
/// the official builds. In-app updates in this fork must only ever install
/// the fork's own packages, so the manifest, the packages and every
/// "download" entry point resolve here instead. Until a platform's package
/// is published the manifest address answers 404 and the app reports
/// "暂无可用更新包"; it never falls back to upstream.
const forkReleasePage = 'https://github.com/bustesoul/RefugeNext/releases';

/// `releases/latest/download/<asset>` always resolves to the asset of that
/// name on the latest release. The release workflow uploads the manifest
/// under the fixed name `latest-<platform>-<architecture>.json`.
String forkUpdateManifest(String platform, String architecture) =>
    '$forkReleasePage/latest/download/latest-$platform-$architecture.json';
