import 'models.dart';

// Adult mode: the Resources guides and the Ask answers.
//
// First drafts, to be reviewed by a GBV specialist / mentor and native
// speakers before release. Afaan Oromoo and Tigrinya fall back to Amharic
// until translated. Helplines: only the police number is listed until other
// services are confirmed with partner organisations.

/// Which guide this is. Sets its icon and colours on screen.
enum GuideKind { signs, chatPrivacy, helpFriend, helplines }

/// One guide on the Resources tab, shown as a screen in the app (nothing is
/// downloaded, so nothing lands in the phone's Downloads folder).
class ResourceGuide {
  const ResourceGuide({
    required this.kind,
    required this.title,
    required this.blurb,
    required this.intro,
    required this.points,
    this.note,
  });

  final GuideKind kind;
  final Tx title;

  /// One line on the Resources list.
  final Tx blurb;
  final Tx intro;
  final List<GuidePoint> points;

  /// Small print at the end.
  final Tx? note;
}

class GuidePoint {
  const GuidePoint(this.title, this.body);
  final Tx title;
  final Tx body;
}

/// A pre-written question on the Ask tab. Answers are written by the team
/// and reviewed by a mentor; nothing is generated.
class AskItem {
  const AskItem({required this.question, required this.answer, this.guide});

  final Tx question;
  final Tx answer;

  /// The guide to read next, if any.
  final GuideKind? guide;
}

ResourceGuide guideOf(GuideKind kind) =>
    resourceGuides.firstWhere((g) => g.kind == kind);

const resourceGuides = [
  ResourceGuide(
    kind: GuideKind.signs,
    title: Tx(am: 'ልብ የሚባሉ ምልክቶች', en: 'Signs to notice'),
    blurb: Tx(
      am: 'ፍቅር ሊመስሉ የሚችሉ ግን ስለ ቁጥጥር የሆኑ ባህሪዎች።',
      en: 'Behaviours that can look like love but are about control.',
    ),
    intro: Tx(
      am: 'ቁጥጥር ብዙ ጊዜ በትንሹ ይጀምራል፤ ከእንክብካቤ ጋርም በቀላሉ ይምታታል። ከእነዚህ ብዙዎቹ የሚያውቋቸው ከሆኑ ለሚያምኑት ሰው ማውራት ጠቃሚ ነው።',
      en: "Control often starts small and is easy to mistake for care. If several of these feel familiar, it's worth talking to someone you trust.",
    ),
    points: [
      GuidePoint(
        Tx(am: 'ስልክዎን ወይም መልእክቶችዎን ይፈትሻል', en: 'Checks your phone or messages'),
        Tx(
          am: 'የይለፍ ቃልዎን መጠየቅ ወይም ውይይቶችዎን ማንበብ ቁጥጥር እንጂ እንክብካቤ አይደለም።',
          en: 'Asking for your passwords or reading your chats is about control, not care.',
        ),
      ),
      GuidePoint(
        Tx(
          am: 'ሁልጊዜ የት እንዳሉ ማወቅ ይፈልጋል',
          en: 'Wants to know where you are, all the time',
        ),
        Tx(
          am: 'ያሉበትን ቦታ መከታተል ወይም ለመፈተሽ ደጋግሞ መደወል።',
          en: 'Tracking your location, or calling again and again to check on you.',
        ),
      ),
      GuidePoint(
        Tx(am: 'ከጓደኞችና ከቤተሰብ ያርቅዎታል', en: 'Keeps you from friends and family'),
        Tx(
          am: 'ሌሎችን በማየትዎ እንዲጸጸቱ ማድረግ ወይም መጥፎ ተጽዕኖ ናቸው ማለት።',
          en: "Making you feel guilty for seeing others, or saying they're a bad influence.",
        ),
      ),
      GuidePoint(
        Tx(am: 'ቅናትን ፍቅር ብሎ ይጠራል', en: 'Calls jealousy love'),
        Tx(
          am: '"የምቀናው ስለምወድሽ ነው" አንድን ሰው ለመቆጣጠር ምክንያት አይሆንም።',
          en: "\"I'm only jealous because I love you\" is no reason to control someone.",
        ),
      ),
      GuidePoint(
        Tx(am: 'ያስፈራዎታል', en: 'Makes you afraid'),
        Tx(
          am: 'መጮህ፣ ማስፈራራት፣ ዕቃ መስበር ወይም አጥብቆ መያዝ በፍጹም ትክክል አይደሉም።',
          en: 'Shouting, threats, breaking things or grabbing are never okay.',
        ),
      ),
      GuidePoint(
        Tx(am: 'ይጫንዎታል', en: 'Pressures you'),
        Tx(
          am: 'ፎቶ እንዲልኩ ወይም የማይፈልጉትን ነገር እንዲያደርጉ መገፋፋት።',
          en: "Pushing you to send photos or do things you don't want to do.",
        ),
      ),
      GuidePoint(
        Tx(am: 'ገንዘብዎን ይቆጣጠራል', en: 'Controls your money'),
        Tx(
          am: 'ገንዘብዎን መውሰድ ወይም ምን ማውጣት እንደሚችሉ መወሰን።',
          en: 'Taking your money, or deciding what you can spend.',
        ),
      ),
    ],
  ),
  ResourceGuide(
    kind: GuideKind.chatPrivacy,
    title: Tx(am: 'ውይይቶችዎን በሚስጥር ይጠብቁ', en: 'Keep your chats private'),
    blurb: Tx(
      am: 'መልእክቶችዎን የሚጠብቁ ቀላል የቴሌግራም ቅንብሮች።',
      en: 'Simple Telegram settings that protect your messages.',
    ),
    intro: Tx(
      am: 'ሌላ ሰው ስልክዎን መክፈት ከቻለ፣ ጥቂት ቅንብሮች ውይይቶችዎን የእርስዎ ብቻ ያደርጋሉ። አብዛኞቹ በቴሌግራም Settings › Privacy and Security ውስጥ ናቸው።',
      en: 'If someone else can open your phone, a few settings keep your chats yours. Most are in Telegram under Settings › Privacy and Security.',
    ),
    points: [
      GuidePoint(
        Tx(am: 'ቴሌግራምን በፓስኮድ ይቆልፉ', en: 'Lock Telegram with a passcode'),
        Tx(
          am: 'Privacy and Security › Passcode Lock። ከዚያ ቴሌግራም በተከፈተ ቁጥር ኮድ ይጠይቃል።',
          en: 'Privacy and Security › Passcode Lock. Telegram then asks for the code each time it opens.',
        ),
      ),
      GuidePoint(
        Tx(am: 'ባለሁለት ደረጃ ማረጋገጫን ያብሩ', en: 'Turn on two-step verification'),
        Tx(
          am: 'Privacy and Security › Two-Step Verification። ማንም በሌላ ስልክ ወደ መለያዎ እንዳይገባ የይለፍ ቃል ያክሉ።',
          en: 'Privacy and Security › Two-Step Verification. Add a password so no one can log in to your account on another phone.',
        ),
      ),
      GuidePoint(
        Tx(am: 'የገቡ መሣሪያዎችን ያረጋግጡ', en: 'Check which devices are logged in'),
        Tx(
          am: 'Settings › Devices። የማያውቁት ስልክ ወይም ኮምፒውተር ካዩ ይንኩትና ያስወጡት።',
          en: "Settings › Devices. If you see a phone or computer you don't know, tap it and end that session.",
        ),
      ),
      GuidePoint(
        Tx(
          am: 'ስልክ ቁጥርዎንና መቼ እንደታዩ ይደብቁ',
          en: 'Hide your number and when you were online',
        ),
        Tx(
          am: 'Privacy and Security › Phone Number እና Last Seen & Online። Nobody ወይም My Contacts ይምረጡ።',
          en: 'Privacy and Security › Phone Number, and Last Seen & Online. Choose Nobody or My Contacts.',
        ),
      ),
      GuidePoint(
        Tx(
          am: 'ለሚስጥራዊ ንግግር Secret Chat ይጠቀሙ',
          en: 'Use a secret chat for private talks',
        ),
        Tx(
          am: 'የሰውየውን ፕሮፋይል ይክፈቱና Secret Chat ይጀምሩ። መልእክቶች በራሳቸው እንዲጠፉ ማድረግ ይችላሉ።',
          en: "Open the person's profile and start a Secret Chat. You can set messages to delete themselves.",
        ),
      ),
      GuidePoint(
        Tx(am: 'የመግቢያ ኮድዎን ለማንም አይስጡ', en: 'Never share your login code'),
        Tx(
          am: 'ቴሌግራም በፍጹም አይጠይቅዎትም። ኮዱን የሚጠይቅ ሰው ወደ መለያዎ ለመግባት እየሞከረ ነው።',
          en: 'Telegram will never ask you for it. Anyone who asks is trying to get into your account.',
        ),
      ),
    ],
    note: Tx(
      am: 'የምናሌ ስሞች እንደ ስልኩና እንደ መተግበሪያው ስሪት በትንሹ ሊለያዩ ይችላሉ።',
      en: 'Menu names can differ a little between phones and app versions.',
    ),
  ),
  ResourceGuide(
    kind: GuideKind.helpFriend,
    title: Tx(am: 'ጓደኛን መርዳት', en: 'Helping a friend'),
    blurb: Tx(
      am: 'ጓደኛዎ ሲያወራዎት ምን ማለት እንዳለብዎና ምን መተው እንዳለብዎ።',
      en: 'What to say, and what to avoid, when a friend opens up.',
    ),
    intro: Tx(
      am: 'ሁሉንም መልስ ማወቅ አያስፈልግዎትም። በደህንነት የሚያናግሩት ሰው መሆን በራሱ ይረዳል።',
      en: "You don't need all the answers. Being someone safe to talk to already helps.",
    ),
    points: [
      GuidePoint(
        Tx(am: 'ያዳምጡ፤ ይመኑ', en: 'Listen, and believe them'),
        Tx(
          am: 'ሳያቋርጡ እንዲናገሩ ይፍቀዱ። እንደሚያምኗቸው ይንገሯቸው።',
          en: 'Let them talk without interrupting. Tell them: "I believe you."',
        ),
      ),
      GuidePoint(
        Tx(am: 'አይውቀሱ፤ አይፍረዱ', en: "Don't blame or judge"),
        Tx(
          am: '"ለምን ዝም ብለሽ አትተዪውም?" ከማለት ይቆጠቡ። መውጣት ከባድ ነው፤ አደገኛም ሊሆን ይችላል።',
          en: "Avoid \"Why don't you just leave?\" Leaving is hard, and it can be dangerous.",
        ),
      ),
      GuidePoint(
        Tx(am: 'እንዲወስኑ ይተዉላቸው', en: 'Let them decide'),
        Tx(
          am: 'አማራጮችን ያቅርቡ፤ ግን አያስገድዱ። ሁኔታቸውን ከማንም በላይ የሚያውቁት እነሱ ናቸው።',
          en: "Offer options, but don't push. They know their situation best.",
        ),
      ),
      GuidePoint(
        Tx(am: 'የፍቅር ጓደኛቸውን አይጋፈጡ', en: "Don't confront the partner"),
        Tx(
          am: 'ይህ ጓደኛዎን ይበልጥ አደጋ ላይ ሊጥል ይችላል።',
          en: 'It can put your friend in more danger.',
        ),
      ),
      GuidePoint(
        Tx(am: 'ቀላል የደህንነት እቅድ ያውጡ', en: 'Make a simple safety plan'),
        Tx(
          am: 'እርዳታ ሲያስፈልጋቸው በመልእክት የሚልኩልዎት ሚስጥራዊ ቃል ይስማሙ።',
          en: 'Agree on a code word they can text you when they need help.',
        ),
      ),
      GuidePoint(
        Tx(am: 'ግንኙነት አያቋርጡ', en: 'Stay in touch'),
        Tx(
          am: 'ለመናገር ዝግጁ ባይሆኑም እንኳ በየጊዜው ይጠይቋቸው።',
          en: "Keep checking in, even if they're not ready to talk.",
        ),
      ),
    ],
  ),
  ResourceGuide(
    kind: GuideKind.helplines,
    title: Tx(am: 'የእርዳታ መስመሮች', en: 'Helplines'),
    blurb: Tx(
      am: 'ማንን መደወል እንዳለብዎ። ያረጋገጥናቸው ቁጥሮች ብቻ ተዘርዝረዋል።',
      en: "Who to call. Only numbers we've confirmed are listed.",
    ),
    intro: Tx(
      am: 'እርስዎ ወይም ሌላ ሰው አሁን አደጋ ላይ ከሆናችሁ ለፖሊስ ይደውሉ።',
      en: 'If you or someone else is in danger right now, call the police.',
    ),
    points: [
      GuidePoint(
        Tx(am: 'ፖሊስ፦ 991', en: 'Police: 991'),
        Tx(am: 'ለአደጋ ጊዜ፣ ቀንም ሆነ ሌሊት።', en: 'For emergencies, day or night.'),
      ),
      GuidePoint(
        Tx(am: 'የሚያምኑት ሰው', en: 'Someone you trust'),
        Tx(
          am: 'ጓደኛ፣ የቤተሰብ አባል፣ መምህር ወይም የጤና ባለሙያ።',
          en: 'A friend, family member, teacher or health worker.',
        ),
      ),
      GuidePoint(
        Tx(
          am: 'የጤና ጣቢያዎችና የሴቶች ማህበራት',
          en: "Health centres and women's associations",
        ),
        Tx(am: 'በሚስጥር ሊረዱ ይችላሉ።', en: 'They can help in confidence.'),
      ),
    ],
    note: Tx(
      am: 'ሌሎች የእርዳታ መስመሮች ከአጋር ድርጅቶች ጋር ሲረጋገጡ ይጨመራሉ።',
      en: 'More helplines will be added once confirmed with partner organisations.',
    ),
  ),
];

const askItems = [
  AskItem(
    question: Tx(
      am: 'የፍቅር ጓደኛ ስልኬን መፈተሹ የተለመደ ነው?',
      en: 'Is it normal for a partner to check my phone?',
    ),
    answer: Tx(
      am: 'አይደለም። የሚያስብልዎ ሰው ያምንዎታል። ስልክዎን መፈተሽ፣ የይለፍ ቃል መጠየቅ ወይም መልእክቶችዎን ማንበብ የመቆጣጠሪያ መንገድ ነው፤ ስለሚወድዎ ነው ቢልም እንኳ።',
      en: "No. Someone who cares about you trusts you. Checking your phone, asking for passwords or reading your messages is a way of controlling you, even if they say it's because they love you.",
    ),
    guide: GuideKind.signs,
  ),
  AskItem(
    question: Tx(
      am: 'ግንኙነቴ ጤናማ መሆኑን እንዴት አውቃለሁ?',
      en: 'How do I know if my relationship is healthy?',
    ),
    answer: Tx(
      am: 'በጤናማ ግንኙነት ውስጥ ደህንነት ይሰማዎታል፤ ጓደኞችዎን ለማየት ነጻ ነዎት፤ "አይሆንም" ማለትም ይችላሉ። ፍርሃት፣ ክትትል ወይም ሁልጊዜ ጥፋተኛ መሆን ከተሰማዎት የሆነ ነገር ትክክል አይደለም።',
      en: "In a healthy relationship you feel safe, you're free to see your friends, and you can say no. If you feel afraid, watched, or always in the wrong, something isn't right.",
    ),
    guide: GuideKind.signs,
  ),
  AskItem(
    question: Tx(
      am: 'የፍቅር ጓደኛዬ ሲናደድ የእኔ ጥፋት ነው?',
      en: 'Is it my fault when my partner gets angry?',
    ),
    answer: Tx(
      am: 'አይደለም። ሁሉም ሰው ለራሱ ድርጊት ኃላፊ ነው። ቁጣ እርስዎን ለመጉዳት፣ ለማስፈራራት ወይም ለመቆጣጠር በፍጹም ምክንያት አይሆንም።',
      en: 'No. Everyone is responsible for how they act. Anger is never an excuse to hurt, threaten or control you.',
    ),
  ),
  AskItem(
    question: Tx(
      am: 'ጓደኛዬ የሚያሳስብ ነገር ነገረችኝ። ምን ላድርግ?',
      en: 'My friend told me something worrying. What should I do?',
    ),
    answer: Tx(
      am: 'ያዳምጡ፣ ይመኑ፣ አይውቀሱ። ቀጣዩን እርምጃ እንዲወስኑ ይተዉላቸው፤ ከጎናቸው እንዳሉም ያስታውሷቸው።',
      en: "Listen, believe them, and don't blame them. Let them decide what happens next, and remind them you're there for them.",
    ),
    guide: GuideKind.helpFriend,
  ),
  AskItem(
    question: Tx(
      am: 'ውይይቶቼን እንዴት በሚስጥር መጠበቅ እችላለሁ?',
      en: 'How can I keep my chats private?',
    ),
    answer: Tx(
      am: 'ቴሌግራምን በፓስኮድ ይቆልፉ፣ ባለሁለት ደረጃ ማረጋገጫን ያብሩ፣ የገቡ መሣሪያዎችንም ያረጋግጡ። ሙሉ ደረጃዎቹ በመመሪያው ውስጥ አሉ።',
      en: 'Lock Telegram with a passcode, turn on two-step verification, and check which devices are logged in. The guide has every step.',
    ),
    guide: GuideKind.chatPrivacy,
  ),
  AskItem(
    question: Tx(am: 'እርዳታ የት ማግኘት እችላለሁ?', en: 'Where can I get help?'),
    answer: Tx(
      am: 'አሁን አደጋ ላይ ከሆኑ ለፖሊስ በ991 ይደውሉ። ለሚያምኑት ሰው፣ ለጤና ጣቢያ ወይም ለሴቶች ማህበር መንገርም ይችላሉ።',
      en: "If you're in danger now, call the police on 991. You can also talk to someone you trust, a health centre or a women's association.",
    ),
    guide: GuideKind.helplines,
  ),
];
