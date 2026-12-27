import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

enum LegalDocument { privacy, terms }

class ConsentPreferences {
  static const analyticsKey = 'consent_analytics';
  static const crashReportingKey = 'consent_crash_reporting';
  static const personalizedKey = 'consent_personalized';

  static Future<bool> analyticsEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(analyticsKey) ?? false;
  }

  static Future<bool> crashReportingEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(crashReportingKey) ?? false;
  }

  static Future<bool> personalizedEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(personalizedKey) ?? false;
  }

  static Future<void> setAnalytics(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(analyticsKey, value);
    try {
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(value);
    } catch (_) {}
  }

  static Future<void> setCrashReporting(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(crashReportingKey, value);
    try {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(value);
    } catch (_) {}
  }

  static Future<void> setPersonalized(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(personalizedKey, value);
  }
}

class LegalDocumentPage extends StatelessWidget {
  const LegalDocumentPage({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final isPrivacy = document == LegalDocument.privacy;
    return Scaffold(
      appBar: AppBar(
        title: Text(isPrivacy ? 'Privacy Policy' : 'Terms of Service'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: SelectableText(
              isPrivacy ? _privacyPolicy : _termsOfService,
              style: const TextStyle(height: 1.55, color: Color(0xFF17202A)),
            ),
          ),
        ),
      ),
    );
  }
}

const _privacyPolicy = '''
RIDDARO PRIVACY POLICY
Effective date: December 26, 2026

Riddaro is operated by Gilded Axis ("Riddaro," "we," "us," or "our"). This policy explains what information Riddaro collects, how it may be used and shared, and the choices available to you.

1. Information we collect
We may collect and process:

- Account information, including email address and authentication identifiers.
- Gameplay and app information, including scores, progress, settings, preferences, puzzle history, difficulty selections, and in-app actions.
- Device and usage information, including IP address, approximate location derived from network data, device type, operating system, app version, language, time zone, cookies or similar identifiers, session activity, referral or source information, diagnostics, and crash data.
- Communications and support information you provide, including messages and attachments.
- Any other information you choose to submit or that becomes available through your use of Riddaro, consistent with applicable law.

We may obtain this information directly from you, automatically through the app and services, or from hosting, analytics, authentication, advertising, payment, or other service providers where applicable.

2. How we use information
We reserve the right to use and process collected information for any legitimate purpose reasonably related to Riddaro, including to:

- Provide, operate, maintain, secure, improve, personalize, and support Riddaro.
- Create and manage accounts and synchronize progress.
- Generate, validate, rank, and distribute puzzles and gameplay experiences.
- Analyze usage, performance, trends, popularity, and player behavior.
- Develop, test, train, and improve software, models, recommendations, features, products, and services.
- Detect fraud, abuse, unauthorized activity, security incidents, and policy violations.
- Communicate administrative notices, updates, offers, promotions, and marketing.
- Conduct research, reporting, benchmarking, advertising, commercialization, and partnerships.
- Comply with legal obligations and enforce or defend our agreements and rights.

We may use data in identifiable, aggregated, de-identified, or anonymized form. We do not use sensitive data categories unless disclosed or required and permitted by law.

3. Sharing
We may share information with our affiliates, contractors, hosting and database providers, authentication providers, analytics and crash-reporting providers, advertisers or sponsorship partners, payment processors, professional advisers, acquirers, and legal or regulatory authorities. We may also share aggregated or de-identified information that cannot reasonably identify you.

We may disclose information when we believe it is reasonably necessary to comply with law or process, protect users or the public, investigate misconduct, or protect Riddaro and our rights.

4. Analytics and advertising
Analytics and crash reporting are off by default. Optional analytics, crash reporting, and personalization can be changed in Riddaro settings. If enabled, providers may receive usage identifiers and technical data. Riddaro does not intentionally collect or store precise location, payment-card numbers, or health data.

5. Cookies and local storage
Web and app services may use cookies, local storage, SDK identifiers, and similar technologies to maintain sessions, remember preferences, support security, measure activity, and improve the service. You can control local storage and optional consent settings through your browser or app settings.

6. Retention
We may retain information for as long as reasonably necessary for the purposes described here, including account operations, security, backups, legal compliance, dispute resolution, and product improvement. We may retain aggregated or de-identified information for an unlimited duration.

7. Account deletion
The account screen allows you to delete your account and locally stored progress. Server-side account and progress records are deleted when the operation completes successfully. Some records may remain temporarily in backups or as required or permitted by law. To request additional deletion or assistance, contact the support channel listed by Riddaro.

8. Your choices
Depending on your location and applicable law, you may have rights to access, correct, delete, export, restrict, or object to processing of personal information, and to withdraw consent. Where supported, use app settings or contact us to make a request. We may verify identity before responding.

9. Children
Riddaro is not directed to children under 13, or the minimum age required in your jurisdiction. We do not knowingly collect personal information from a child where doing so requires parental consent. If we learn that we collected it improperly, we will take reasonable steps to delete it.

10. International transfers
Information may be processed in countries that have different data protection laws. We use reasonable contractual and organizational safeguards where required.

11. Changes
We may update this policy as Riddaro changes. Material changes will be highlighted in the app or by another reasonable method.

12. Contact
Privacy questions or requests may be sent through Riddaro's support or account screen once a contact channel is published.

This policy is a general disclosure and may require review and modification by qualified counsel before commercial launch.
''';

const _termsOfService = '''
RIDDARO TERMS OF SERVICE
Effective date: December 26, 2026

By accessing or using Riddaro, you agree to these Terms.

1. Eligibility and account
You must be legally able to enter this agreement and meet the minimum age applicable in your jurisdiction. You are responsible for account information, credentials, and activity on your account. Keep credentials secure and notify Riddaro of unauthorized use.

2. License
We grant you a limited, revocable, non-exclusive, non-transferable license to use Riddaro for personal, non-commercial entertainment. You may not copy, modify, reverse engineer, scrape, redistribute, resell, or exploit Riddaro except where prohibited by law.

3. Acceptable use
You may not use Riddaro to violate law; interfere with the service; bypass security or limits; exploit vulnerabilities; submit malicious content; impersonate others; or use automation or accounts to abuse rankings or systems.

4. User content and submissions
You retain rights you have in content you submit. You grant Riddaro a worldwide, royalty-free, transferable, sublicensable, irrevocable license to host, store, reproduce, modify, adapt, display, distribute, and create derivative works from submitted content for operating, improving, promoting, and commercializing Riddaro. This license ends for public material when deleted, except for reasonable backup, archive, and legally permitted copies.

5. Data and communications
Use of Riddaro is subject to the Privacy Policy. Riddaro may collect and use data in accordance with that policy and applicable law. We may send administrative messages and, where permitted, promotional communications.

6. Rankings and progress
Scores, rankings, streaks, achievements, and progress may be modified, reset, or removed for security, maintenance, fraud, abuse, or operational reasons.

7. Intellectual property
Riddaro, Gilded Axis, game names, software, designs, graphics, and branding are owned or licensed by Gilded Axis. These Terms do not transfer ownership to you.

8. Third-party services
Riddaro may integrate third-party providers and links. Their terms and privacy practices govern those services.

9. Disclaimers
RIDDARO IS PROVIDED "AS IS" AND "AS AVAILABLE." TO THE MAXIMUM EXTENT PERMITTED BY LAW, WE DISCLAIM WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, TITLE, AND NON-INFRINGEMENT. WE DO NOT WARRANT THAT ANY FEATURE WILL BE ERROR-FREE, AVAILABLE, OR ACHIEVE A PARTICULAR RESULT.

10. Limitation of liability
TO THE MAXIMUM EXTENT PERMITTED BY LAW, GILDED AXIS AND ITS AFFILIATES, OFFICERS, EMPLOYEES, AND PROVIDERS WILL NOT BE LIABLE FOR INDIRECT, INCIDENTAL, SPECIAL, CONSEQUENTIAL, EXEMPLARY, OR PUNITIVE DAMAGES, OR LOST PROFITS, DATA, GOODWILL, OR USE. OUR TOTAL LIABILITY FOR ANY CLAIM WILL NOT EXCEED THE GREATER OF AMOUNTS YOU PAID US IN THE TWELVE MONTHS BEFORE THE CLAIM OR \$100.

11. Indemnity
Where permitted, you agree to indemnify Riddaro and its representatives for claims arising from your misuse of the service, your submitted content, or your violation of law or these Terms.

12. Termination
We may suspend or terminate access for actual or suspected violations, risk, operational reasons, or legal requirements. You may stop using Riddaro and delete your account.

13. Governing law
These Terms are governed by the laws of the jurisdiction selected by Riddaro for publication, without regard to conflict-of-law rules, unless mandatory local law provides otherwise.

14. Changes
We may update these Terms. Continued use after an updated effective date constitutes acceptance to the extent permitted by law.

15. Contact
Use Riddaro's in-app support or account screen once a contact channel is published.

These Terms are a general template and may require review and modification by qualified counsel before commercial launch.
''';
