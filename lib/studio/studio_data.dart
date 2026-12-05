import 'package:flutter/material.dart';

import '../l10n/lang.dart';

// Studio: organisations that pay for educational stories, and the words the
// Studio screens use.
//
// IMPORTANT: the organisations below are SAMPLE listings for building and
// testing the feature. Before release, replace them with organisations that
// have actually agreed to take part, with their real budgets and deadlines,
// and set [kStudioDemo] to false. The Amharic here is a first draft for a
// native speaker to review; Afaan Oromoo and Tigrinya fall back to Amharic.

/// While true, the Studio shows a "sample listings" note and applications
/// are kept on this phone only (nothing is sent anywhere).
const bool kStudioDemo = true;

/// How a story is told.
enum StoryFormat {
  text(
    Icons.description_outlined,
    Tx(am: 'ጽሑፍ / PDF', en: 'Text / PDF'),
    Tx(
      am: 'PDF፣ Word ወይም ጽሑፍ ፋይል ይላኩ።',
      en: 'Send a PDF, Word or plain-text file.',
    ),
    ['pdf', 'doc', 'docx', 'txt'],
  ),
  illustration(
    Icons.brush_outlined,
    Tx(am: 'ስዕል', en: 'Illustration'),
    Tx(
      am: 'የተሳሉ ገጾችን እንደ ምስል ወይም PDF ይላኩ።',
      en: 'Send your drawn pages as images or one PDF.',
    ),
    ['jpg', 'jpeg', 'png', 'pdf'],
  ),
  voice(
    Icons.mic_none_rounded,
    Tx(am: 'ድምጽ', en: 'Voice'),
    Tx(
      am: 'ታሪኩን በድምጽዎ ይቅዱ ወይም የድምጽ ፋይል ይላኩ።',
      en: 'Record the story in your voice, or send an audio file.',
    ),
    ['mp3', 'm4a', 'wav', 'aac', 'ogg', 'webm'],
  );

  const StoryFormat(this.icon, this.label, this.hint, this.extensions);

  final IconData icon;
  final Tx label;
  final Tx hint;

  /// File types accepted for this format.
  final List<String> extensions;
}

/// The kind of organisation, used to group the list.
enum OrgKind {
  bank(Tx(am: 'ባንኮች እና የገንዘብ ተቋማት', en: 'Banks & finance')),
  ngo(Tx(am: 'መንግሥታዊ ያልሆኑ ድርጅቶች', en: 'NGOs')),
  education(Tx(am: 'ትምህርት እና ወጣቶች', en: 'Schools & youth')),
  media(Tx(am: 'ሚዲያ', en: 'Media'));

  const OrgKind(this.label);

  final Tx label;
}

/// One organisation's open call for stories.
class StudioCall {
  const StudioCall({
    required this.id,
    required this.name,
    required this.kind,
    required this.color,
    required this.topic,
    required this.about,
    required this.lookingFor,
    required this.formats,
    required this.payMin,
    required this.payMax,
    required this.closes,
    required this.audience,
  });

  final String id;

  /// The organisation's own name (not translated).
  final String name;
  final OrgKind kind;

  /// Tile colour behind the organisation's initials.
  final Color color;

  /// One line: what stories they want.
  final Tx topic;
  final Tx about;
  final List<Tx> lookingFor;
  final List<StoryFormat> formats;

  /// Payment for a selected story, in Ethiopian birr.
  final int payMin;
  final int payMax;

  /// Last day to apply.
  final DateTime closes;
  final Tx audience;

  String get initials {
    final words = name.split(' ').where((w) => w.isNotEmpty).toList();
    return words.take(2).map((w) => w[0].toUpperCase()).join();
  }

  bool isOpen(DateTime now) =>
      !now.isAfter(DateTime(closes.year, closes.month, closes.day, 23, 59));
}

/// SAMPLE listings (see the note at the top of this file).
final List<StudioCall> studioCalls = [
  StudioCall(
    id: 'enat-bank',
    name: 'Enat Bank',
    kind: OrgKind.bank,
    color: const Color(0xFFF3E1EC),
    topic: const Tx(
      am: 'የሴቶች የገንዘብ ነፃነት እና የኢኮኖሚ ጥቃትን ማወቅ',
      en: "Women's money independence and spotting economic abuse",
    ),
    about: const Tx(
      am: 'ሴቶች የራሳቸውን ገንዘብ እንዲቆጣጠሩ እና አጋር ገንዘባቸውን ሲቆጣጠር እንዲያውቁ የሚረዱ አጫጭር ታሪኮችን ይፈልጋል።',
      en:
          'Looking for short stories that help women keep control of their '
          'own money, and notice when a partner takes it away.',
    ),
    lookingFor: const [
      Tx(
        am: 'አጋር ደመወዝን፣ ካርድን ወይም የስልክ ገንዘብን ሲወስድ',
        en: 'A partner taking wages, a bank card or mobile money',
      ),
      Tx(
        am: 'የራስን የቁጠባ ሂሳብ መክፈት እና በምስጢር መያዝ',
        en: 'Opening and keeping a savings account of your own',
      ),
      Tx(
        am: 'ከ 5 እስከ 10 ደቂቃ የሚነበብ፣ ተስፋ ያለው መጨረሻ',
        en: 'A 5 to 10 minute read with a hopeful ending',
      ),
    ],
    formats: const [StoryFormat.text, StoryFormat.illustration],
    payMin: 3000,
    payMax: 8000,
    closes: DateTime(2027, 1, 31),
    audience: const Tx(am: 'ወጣት ሴቶች (18+)', en: 'Young women (18+)'),
  ),
  StudioCall(
    id: 'tsehay-microfinance',
    name: 'Tsehay Microfinance',
    kind: OrgKind.bank,
    color: const Color(0xFFFBEBD5),
    topic: const Tx(
      am: 'ለአነስተኛ ነጋዴ ሴቶች የቁጠባ እና የብድር ታሪኮች',
      en: 'Saving and borrowing stories for women in small business',
    ),
    about: const Tx(
      am: 'በገበያ ለሚሰሩ ሴቶች በቀላል ቋንቋ የሚነገሩ የድምጽ ታሪኮችን ይፈልጋል።',
      en:
          'Wants stories in simple words, told aloud, for women who trade at '
          'the market.',
    ),
    lookingFor: const [
      Tx(
        am: 'ገንዘብ በቤተሰብ ውስጥ በፍትሐዊነት ሲወሰን',
        en: 'Money decisions shared fairly at home',
      ),
      Tx(am: 'ከ 3 እስከ 6 ደቂቃ ድምጽ', en: '3 to 6 minutes of audio'),
    ],
    formats: const [StoryFormat.voice],
    payMin: 2000,
    payMax: 5000,
    closes: DateTime(2027, 2, 15),
    audience: const Tx(am: 'አዋቂዎች', en: 'Adults'),
  ),
  StudioCall(
    id: 'hope-bridge',
    name: 'Hope Bridge Foundation',
    kind: OrgKind.ngo,
    color: const Color(0xFFE3EFE6),
    topic: const Tx(
      am: 'በግንኙነት ውስጥ እንክብካቤ ከቁጥጥር ጋር',
      en: 'Care versus control in relationships',
    ),
    about: const Tx(
      am: 'ወጣቶች ጤናማ ግንኙነትን ከቁጥጥር እንዲለዩ የሚረዱ ታሪኮችን በሁሉም መልኩ ይቀበላል።',
      en:
          'Takes stories in any format that help young people tell a healthy '
          'relationship from a controlling one.',
    ),
    lookingFor: const [
      Tx(am: 'ጓደኛ ሲያስተውል እና ሲረዳ', en: 'A friend who notices and helps'),
      Tx(
        am: 'ስልክ መፈተሽ፣ ቅናት፣ ከቤተሰብ ማራቅ',
        en: 'Phone checking, jealousy, cutting off family',
      ),
      Tx(am: 'ግራፊክ ጥቃት የሌለበት', en: 'No graphic violence'),
    ],
    formats: const [
      StoryFormat.text,
      StoryFormat.illustration,
      StoryFormat.voice,
    ],
    payMin: 4000,
    payMax: 10000,
    closes: DateTime(2027, 3, 1),
    audience: const Tx(am: 'ወጣቶች (15–24)', en: 'Young people (15–24)'),
  ),
  StudioCall(
    id: 'bright-path',
    name: "Bright Path Children's Fund",
    kind: OrgKind.ngo,
    color: const Color(0xFFE2ECF6),
    topic: const Tx(
      am: 'ለልጆች፡ ደህንነቱ የተጠበቀ እና ያልተጠበቀ ንክኪ',
      en: 'For children: safe and unsafe touch',
    ),
    about: const Tx(
      am: 'ልጆች "አይሆንም" እንዲሉ እና የሚያምኑትን ትልቅ ሰው እንዲነግሩ የሚያስተምሩ የሥዕል ታሪኮች።',
      en:
          'Picture stories that teach children to say no and tell a grown-up '
          'they trust.',
    ),
    lookingFor: const [
      Tx(am: 'ከ 8 እስከ 16 ገጽ ስዕል', en: '8 to 16 illustrated pages'),
      Tx(am: 'ለ 4–9 ዓመት ልጆች ቀላል ቃላት', en: 'Simple words for ages 4–9'),
    ],
    formats: const [StoryFormat.illustration, StoryFormat.voice],
    payMin: 5000,
    payMax: 12000,
    closes: DateTime(2027, 1, 20),
    audience: const Tx(am: 'ልጆች (4–9)', en: 'Children (4–9)'),
  ),
  StudioCall(
    id: 'youth-centres',
    name: 'Addis Youth Centre Network',
    kind: OrgKind.education,
    color: const Color(0xFFEDE6F7),
    topic: const Tx(
      am: 'ለክፍል ውይይት የሚሆኑ አጫጭር ታሪኮች',
      en: 'Short stories to discuss in class',
    ),
    about: const Tx(
      am: 'አስተማሪዎች በክፍል ውስጥ ሊያነቧቸው እና ሊወያዩባቸው የሚችሉ ታሪኮች።',
      en: 'Stories teachers can read aloud and talk about with a class.',
    ),
    lookingFor: const [
      Tx(
        am: 'በመጨረሻ 3 የውይይት ጥያቄዎች',
        en: 'Three discussion questions at the end',
      ),
      Tx(am: 'ከ 800 ቃላት ያልበለጠ', en: 'No more than 800 words'),
    ],
    formats: const [StoryFormat.text],
    payMin: 1500,
    payMax: 4000,
    closes: DateTime(2026, 11, 30),
    audience: const Tx(am: 'ተማሪዎች (12–18)', en: 'Students (12–18)'),
  ),
  StudioCall(
    id: 'story-radio',
    name: 'Kids Story Radio',
    kind: OrgKind.media,
    color: const Color(0xFFFDE7DF),
    topic: const Tx(
      am: 'ለሬዲዮ የሚነበቡ የቤተሰብ ታሪኮች',
      en: 'Family stories read on the radio',
    ),
    about: const Tx(
      am: 'በሳምንታዊ ፕሮግራም የሚተላለፉ፣ ስለ መከባበር እና ደግነት የሚናገሩ የድምጽ ታሪኮች።',
      en:
          'Audio stories about respect and kindness at home, for a weekly '
          'programme.',
    ),
    lookingFor: const [
      Tx(
        am: 'ግልጽ ድምጽ፣ ጸጥ ያለ ቦታ',
        en: 'A clear voice, recorded somewhere quiet',
      ),
      Tx(am: 'ከ 5 ደቂቃ ያልበለጠ', en: 'Up to 5 minutes'),
    ],
    formats: const [StoryFormat.voice, StoryFormat.text],
    payMin: 2500,
    payMax: 6000,
    closes: DateTime(2027, 2, 28),
    audience: const Tx(am: 'ቤተሰቦች', en: 'Families'),
  ),
];

StudioCall studioCallById(String id) =>
    studioCalls.firstWhere((c) => c.id == id);

/// How the applicant wants to be paid if selected.
enum PayoutMethod {
  telebirr(Tx(am: 'ቴሌብር', en: 'telebirr')),
  bank(Tx(am: 'የባንክ ሂሳብ', en: 'Bank account'));

  const PayoutMethod(this.label);

  final Tx label;
}

/// Words used on the Studio screens.
abstract final class StudioText {
  static const subtitle = Tx(
    am: 'ትምህርታዊ ታሪክ ይጻፉ፣ ይሳሉ ወይም ይቅዱ። ድርጅቶች ለመረጧቸው ታሪኮች ይከፍላሉ።',
    en:
        'Write, draw or voice an educational story. Organisations pay for '
        'the ones they choose.',
  );
  static const demoNote = Tx(
    am: 'እነዚህ ለሙከራ የቀረቡ ናሙና ዝርዝሮች ናቸው። ማመልከቻዎች ወደየትም አይላኩም።',
    en:
        'Sample listings for testing. Applications are kept on this phone '
        'and not sent anywhere yet.',
  );
  static const step1 = Tx(am: 'ድርጅት ይምረጡ', en: 'Pick an organisation');
  static const step2 = Tx(am: 'ታሪክዎን ይላኩ', en: 'Send your story');
  static const step3 = Tx(am: 'ከተመረጠ ይከፈልዎታል', en: 'Get paid if chosen');
  static const all = Tx(am: 'ሁሉም', en: 'All');
  static const noneMatch = Tx(
    am: 'በዚህ መልክ ታሪክ የሚቀበል ድርጅት የለም።',
    en: 'No organisation is taking stories in this format right now.',
  );
  static const myApplications = Tx(am: 'የእኔ ማመልከቻዎች', en: 'My applications');
  static const underReview = Tx(am: 'በግምገማ ላይ', en: 'Under review');
  static const closed = Tx(am: 'ተዘግቷል', en: 'Closed');
  static const closes = Tx(am: 'የሚዘጋው', en: 'Closes');
  static const birr = Tx(am: 'ብር', en: 'ETB');
  static const perStory = Tx(am: 'ለአንድ ታሪክ', en: 'per story');
  static const about = Tx(am: 'ስለ ጥሪው', en: 'About this call');
  static const lookingFor = Tx(am: 'የሚፈልጉት', en: "What they're looking for");
  static const formats = Tx(am: 'የሚቀበሉት መልክ', en: 'Formats accepted');
  static const audience = Tx(am: 'ለማን', en: 'Audience');
  static const howPaid = Tx(am: 'ክፍያ እንዴት ነው', en: 'How payment works');
  static const howPaidBody = Tx(
    am: 'ድርጅቱ ሁሉንም ማመልከቻዎች ይገመግማል። ታሪክዎ ከተመረጠ ያገኝዎታል፣ ውል ይፈራረማሉ፣ ከዚያም በመረጡት መንገድ ይከፈልዎታል። ካልተመረጠ ታሪኩ የእርስዎ ሆኖ ይቀራል።',
    en:
        'The organisation reviews every application. If your story is '
        'chosen they contact you, you both sign an agreement, and then they '
        "pay you the way you picked. If it isn't chosen, the story stays "
        'yours.',
  );
  static const apply = Tx(am: 'በታሪክ ያመልክቱ', en: 'Apply with a story');
  static const applied = Tx(
    am: 'አመልክተዋል · በግምገማ ላይ',
    en: 'Applied · under review',
  );
  static const applyTitle = Tx(am: 'ማመልከቻ', en: 'Apply');
  static const chooseFormat = Tx(am: 'የታሪኩ መልክ', en: 'Story format');
  static const storyTitle = Tx(am: 'የታሪኩ ርዕስ', en: 'Story title');
  static const summary = Tx(am: 'አጭር ማጠቃለያ', en: 'Short summary');
  static const summaryHint = Tx(
    am: 'ታሪኩ ስለምንድነው፣ ምን ያስተምራል? (ቢያንስ 40 ፊደል)',
    en: 'What is it about, and what does it teach? (at least 40 characters)',
  );
  static const yourStory = Tx(am: 'ታሪክዎ', en: 'Your story');
  static const chooseFile = Tx(am: 'ፋይል ይምረጡ', en: 'Choose a file');
  static const changeFile = Tx(am: 'ፋይል ይቀይሩ', en: 'Change file');
  static const record = Tx(am: 'ይቅዱ', en: 'Record');
  static const stopRecording = Tx(am: 'ቀረጻ አቁም', en: 'Stop recording');
  static const recorded = Tx(am: 'የተቀዳ ድምጽ', en: 'Voice recording');
  static const micDenied = Tx(
    am: 'ማይክሮፎን መጠቀም አልተፈቀደም።',
    en: "Microphone access wasn't allowed.",
  );
  static const fileTooBig = Tx(
    am: 'ፋይሉ ከ 20 MB በላይ ነው።',
    en: 'That file is over 20 MB.',
  );
  static const yourDetails = Tx(am: 'የእርስዎ መረጃ', en: 'Your details');
  static const yourName = Tx(am: 'ሙሉ ስም', en: 'Full name');
  static const phone = Tx(am: 'ስልክ ቁጥር', en: 'Phone number');
  static const payout = Tx(am: 'ከተመረጠ ክፍያ በ', en: 'If chosen, pay me by');
  static const accountNumber = Tx(
    am: 'የሂሳብ ቁጥር እና ባንክ',
    en: 'Account number and bank',
  );
  static const ownWork = Tx(
    am: 'ይህ ታሪክ የራሴ ሥራ ነው። ድርጅቱ ከመረጠው እና ከከፈለ ሊጠቀምበት ይችላል።',
    en:
        'This story is my own work. The organisation may use it only if '
        'they choose it and pay me.',
  );
  static const required = Tx(am: 'ያስፈልጋል', en: 'Required');
  static const submit = Tx(am: 'ማመልከቻ ላክ', en: 'Send application');
  static const submitDemo = Tx(am: 'ማመልከቻ አስቀምጥ', en: 'Save application');
  static const sentTitle = Tx(am: 'ማመልከቻዎ ደርሷል', en: 'Application sent');
  static const savedTitle = Tx(am: 'ማመልከቻዎ ተቀምጧል', en: 'Application saved');
  static const sentBody = Tx(
    am: 'ታሪክዎ ከተመረጠ ድርጅቱ በስልክዎ ያገኝዎታል።',
    en: 'If your story is chosen, the organisation will call you.',
  );
  static const savedBody = Tx(
    am: 'ይህ የሙከራ ስሪት ነው፤ ማመልከቻው በዚህ ስልክ ላይ ብቻ ተቀምጧል። ከመተግበሪያው ሲወጡ ይጠፋል።',
    en:
        'This is a test version: the application is kept on this phone only, '
        'and is forgotten when you leave the app.',
  );
  static const sendError = Tx(
    am: 'መላክ አልተቻለም። እንደገና ይሞክሩ።',
    en: "Couldn't send. Please try again.",
  );

  // The redesigned screens (list, call page, three-step application).
  static const howItWorks = Tx(am: 'እንዴት ይሰራል', en: 'How it works');
  static const openCalls = Tx(am: 'ክፍት ጥሪዎች', en: 'Open calls');
  static const aboutStory = Tx(am: 'ስለ ታሪኩ', en: 'About your story');
  static const step = Tx(am: 'ደረጃ {n} ከ {total}', en: 'Step {n} of {total}');
  static const orChooseFile = Tx(am: 'ወይም ፋይል ይምረጡ', en: 'or choose a file');
  static const recording = Tx(am: 'በመቅዳት ላይ', en: 'Recording');
  static const tapToRecord = Tx(am: 'ለመቅዳት ይንኩ', en: 'Tap to record');
  static const fileTypes = Tx(am: 'የሚቀበሉ ፋይሎች', en: 'Accepted files');
  static const maxSize = Tx(am: 'እስከ 20 MB', en: 'up to 20 MB');

  /// "Step 2 of 3" in the reader's language.
  static String stepOf(int n, int total, Lang lang) =>
      step.of(lang).replaceAll('{n}', '$n').replaceAll('{total}', '$total');
}
