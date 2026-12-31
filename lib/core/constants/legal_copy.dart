class LegalSection {
  const LegalSection(this.heading, this.body);

  final String heading;
  final String body;
}

class LegalCopy {
  LegalCopy._();

  static const appName = 'ChronoFix';
  static const appVersion = '1.0.0';
  static const contactEmail = 'neohkaizhi.dev@gmail.com';
  static const publisher = 'Neoh Kai Zhi';
  static final lastUpdatedDate = DateTime(2026, 12, 31);

  /// Bump with [lastUpdatedDate] when the legal text changes materially. Users
  /// who accepted a lower number must accept again before using the app.
  static const legalVersion = 1;

  static const privacyPolicyTitle = 'Privacy Policy';
  static const termsOfServiceTitle = 'Terms of Service';

  static const privacyPolicy = <LegalSection>[
    LegalSection(
      '1. The Short Version',
      '$appName is published by $publisher ("we", "us", or "our"); you can reach us at '
          '$contactEmail.\n\n'
          'As of this version, $appName does not use a backend server or '
          'require an account, and the App itself does not request internet '
          'access. Everything runs locally on your device. There are no ads, '
          'analytics, or tracking tools built into the App.',
    ),
    LegalSection(
      '2. Files & Data the App Accesses',
      '$appName only reads and updates the photos, videos, and optional '
          'Google Takeout metadata files inside folders you explicitly choose.\n\n'
          'When you apply a fix, the App can update the file\'s modified '
          'timestamp and, on Android when enabled, its embedded EXIF date '
          'tags or MP4/MOV header dates. Your media files never leave your '
          'device and are never '
          'uploaded anywhere.\n\n'
          'The App saves your preferences, custom filename rules, undo '
          'backup records (original file paths, timestamps, file sizes, and '
          'modified EXIF tag and video header values), and a record that you '
          'accepted these documents (the version, date and time) locally on '
          'your device.',
    ),
    LegalSection(
      '3. Storage Permissions',
      'On Android, $appName requests file access (such as All Files Access '
          'on Android 11+) solely so it can inspect folders you select and '
          'update original media timestamps in place without creating '
          'duplicates.\n\n'
          'On iOS, the App uses the system folder picker to access the files '
          'you select. The App does not request contacts, '
          'microphone, camera, or location permissions.',
    ),
    LegalSection(
      '4. Everything Stays Local',
      'Your settings, patterns, and backup database are stored inside the '
          'App\'s private storage on your device. There is no cloud sync, '
          'and we never receive your photos, videos, file names, or backup '
          'history unless you choose to email or share them with us.\n\n'
          'Device backups: on Android, the App opts out of automatic cloud '
          'backup (android:allowBackup="false"), so its local database and '
          'settings are not uploaded to Google Drive device backups.\n\n'
          'Your phone, operating system, and app store run separately from '
          'the App. Platform-level crash or usage diagnostics you turn on '
          'in system settings are handled under the platform provider\'s own '
          'privacy policy.',
    ),
    LegalSection(
      '5. Reaching Out to Support',
      'If you email $contactEmail, we receive your email address and '
          'whatever you choose to include in your message. Our email is '
          'provided by Google (Gmail), which processes messages under its own '
          'terms. We use support emails only to reply to you and improve the '
          'App, and keep them until the issue is resolved and then for up to '
          '12 months, after which we delete them. You can ask us at any time '
          'to access, correct, or delete emails you sent us.',
    ),
    LegalSection(
      '6. You Are in Control',
      'Because everything stays on your device, you have full control:\n\n'
          '• Review proposed date changes before applying them.\n'
          '• Keep "Backup for Undo" enabled to restore previous timestamps, '
          'EXIF tags and video header dates from the History tab.\n'
          '• Delete backup sessions or custom filename rules inside the App.\n'
          '• Uninstall the App to remove its local settings, patterns, and '
          'backup database. Your photos and videos stay on your device.',
    ),
    LegalSection(
      '7. Security & Limitations',
      'The App\'s internal database and settings are protected by your '
          'operating system\'s app sandbox, lock screen, and device '
          'encryption, though the files are not separately encrypted by the '
          'App. We cannot guarantee the safety of data on a lost, shared, or '
          'compromised device.',
    ),
    LegalSection(
      '8. Children\'s Privacy',
      '$appName does not knowingly collect personal information from anyone, '
          'including children. If you believe a child has emailed us, please '
          'contact $contactEmail and we will delete the message.',
    ),
    LegalSection(
      '9. Policy Updates',
      'This policy may change occasionally. The date at the top shows when '
          'it was last updated. You can always review the current version '
          'from Settings inside the App.',
    ),
    LegalSection(
      '10. Questions?',
      'If you have any questions about your privacy, email $contactEmail.',
    ),
  ];

  static const termsOfService = <LegalSection>[
    LegalSection(
      '1. Agreeing to the Terms',
      'By downloading or using $appName (the "App"), '
          'you agree to these Terms of Service. If you do not agree, please '
          'do not use the App. The App is published by $publisher '
          '("we", "us", or "our").',
    ),
    LegalSection(
      '2. What the App Does',
      '$appName is an offline utility that helps you inspect and edit '
          'timestamps, photo EXIF date tags, and video header dates of '
          'supported files stored on your device, using filenames, Google '
          'Takeout sidecar files, or manual dates you choose.',
    ),
    LegalSection(
      '3. Backups & Your Responsibilities',
      'Modifying files and metadata in place carries an inherent risk of '
          'unexpected changes if a file is corrupted, interrupted during '
          'writing, or handled differently by third-party gallery apps.\n\n'
          'You are responsible for: (a) reviewing proposed date changes '
          'before applying them; (b) keeping independent backups of important '
          'photos and videos; and (c) verifying that you have the right to '
          'modify the files you select.',
    ),
    LegalSection(
      '4. No Warranties',
      'TO THE EXTENT PERMITTED BY LAW, THE APP IS PROVIDED "AS IS" AND "AS '
          'AVAILABLE," WITHOUT WARRANTIES OF ANY KIND, EXPRESS OR IMPLIED. '
          'WE DO NOT PROMISE THAT THE APP WILL BE ERROR-FREE, UNINTERRUPTED, '
          'OR COMPATIBLE WITH EVERY FILE FORMAT, DEVICE, OR GALLERY APP. '
          'NOTHING IN THESE TERMS REMOVES RIGHTS YOU HAVE UNDER MANDATORY '
          'CONSUMER PROTECTION LAW.',
    ),
    LegalSection(
      '5. Limiting Liability',
      'TO THE MAXIMUM EXTENT ALLOWED BY LAW, WE ARE NOT LIABLE FOR '
          'INDIRECT, INCIDENTAL, OR CONSEQUENTIAL DAMAGES, OR FOR LOSS OR '
          'CORRUPTION OF FILES OR DATA ARISING FROM YOUR USE OF THE APP. '
          'OUR TOTAL LIABILITY SHALL NOT EXCEED THE GREATER OF (A) WHAT YOU '
          'PAID FOR THE APP IN THE PAST 12 MONTHS, OR (B) \$10 USD.\n\n'
          'NOTHING IN THESE TERMS EXCLUDES OR LIMITS LIABILITY THAT CANNOT '
          'BE EXCLUDED OR LIMITED BY LAW.',
    ),
    LegalSection(
      '6. Updates to the App and Terms',
      'The App may be updated, changed, or discontinued at any time. These '
          'Terms may also change; the date at the top shows the latest update. '
          'When a change is material, the App asks you to accept the revised '
          'Terms before you continue using it.',
    ),
    LegalSection(
      '7. Governing Law',
      'These Terms are governed by the laws of Malaysia, except where the '
          'mandatory consumer protection laws of your own country override '
          'this and give you additional rights.',
    ),
    LegalSection(
      '8. Contact',
      'If you have questions about these Terms, reach out at $contactEmail.',
    ),
  ];
}
