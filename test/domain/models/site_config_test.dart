import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/domain/models/site_config.dart';

void main() {
  test('only https WhatsApp links pass', () {
    expect(isCommunityLink('https://chat.whatsapp.com/abc'), isTrue);
    expect(isCommunityLink('https://whatsapp.com/channel/abc'), isTrue);
    expect(isCommunityLink('http://chat.whatsapp.com/abc'), isFalse);
    expect(isCommunityLink('https://whatsapp.com.evil.example/abc'), isFalse);
    expect(isCommunityLink('javascript:alert(1)'), isFalse);
    expect(isCommunityLink(null), isFalse);
  });

  test('the card shows only when enabled and a link survived', () {
    expect(const Community(enabled: true).isShown, isFalse);
    expect(const Community(enabled: true, groupUrl: 'https://chat.whatsapp.com/a').isShown, isTrue);
  });
}
