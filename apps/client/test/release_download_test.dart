import 'package:flutter_test/flutter_test.dart';
import 'package:budgetism/release_download_native.dart';

void main() {
  bool first(String url) => isAllowedReleaseDownloadUri(Uri.parse(url), firstHop: true);
  bool redirect(String url) => isAllowedReleaseDownloadUri(Uri.parse(url), firstHop: false);
  const asset = 'budgetism/releases/download/v0.1.0-dev.28/Budgetism-Windows-x64.zip';

  test('first download hop accepts the original owner and TechSavageWorks only', () {
    expect(first('https://github.com/TechSavage1989/$asset'), isTrue);
    expect(first('https://github.com/TechSavageWorks/$asset'), isTrue);
    expect(first('https://github.com/evil/$asset'), isFalse);
    expect(first('https://github.com/TechSavageWorks/other/releases/download/v1/Budgetism-Windows-x64.zip'), isFalse);
  });
  test('first download hop keeps HTTPS, host, port and credential checks', () {
    expect(first('http://github.com/TechSavageWorks/$asset'), isFalse);
    expect(first('https://github.com:8443/TechSavageWorks/$asset'), isFalse);
    expect(first('https://user@github.com/TechSavageWorks/$asset'), isFalse);
    expect(first('https://objects.githubusercontent.com/TechSavageWorks/$asset'), isFalse);
    expect(first('https://evil.example/TechSavageWorks/$asset'), isFalse);
  });
  test('owner redirect after the move and asset-host redirects stay on the allowlist', () {
    expect(redirect('https://github.com/TechSavageWorks/$asset'), isTrue);
    expect(redirect('https://release-assets.githubusercontent.com/github-production-release-asset/1/x'), isTrue);
    expect(redirect('https://objects.githubusercontent.com/github-production-release-asset-2e65be/1/x'), isTrue);
    expect(redirect('https://evil.example/TechSavageWorks/$asset'), isFalse);
    expect(redirect('http://release-assets.githubusercontent.com/x'), isFalse);
  });
}
