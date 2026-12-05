import 'dart:ui';

import 'models.dart';

// "Young Women" shelf: Hiwot's story.
//
// The reader plays Hiwot's best friend. Kind replies build Hiwot's trust and
// unlock more of what she is going through.
//
// Content and translations are a first draft for review by GBV specialists
// and native speakers before release.

const _hiwot = Figure(
  id: 'hiwot',
  x: 0.38,
  skin: Skin.warm,
  outfit: Color(0xFF26A69A),
  hair: Hair.braids,
  dress: true,
);
const _dawit = Figure(
  id: 'dawit',
  x: 0.66,
  skin: Skin.deep,
  outfit: Color(0xFF3949AB),
);
const _friend = Figure(
  id: 'friend',
  x: 0.66,
  skin: Skin.brown,
  outfit: Color(0xFFFFA726),
  hair: Hair.puffs,
  dress: true,
);
const _mother = Figure(
  id: 'mother',
  x: 0.16,
  skin: Skin.deep,
  outfit: Color(0xFFEC407A),
  hair: Hair.scarf,
  dress: true,
);

Figure _s(Mood m, {Prop? holding, double x = 0.38}) => Figure(
  id: _hiwot.id,
  x: x,
  skin: _hiwot.skin,
  outfit: _hiwot.outfit,
  hair: _hiwot.hair,
  dress: true,
  mood: m,
  holding: holding,
);

Figure _d(Mood m, {Prop? holding}) => Figure(
  id: _dawit.id,
  x: _dawit.x,
  skin: _dawit.skin,
  outfit: _dawit.outfit,
  mood: m,
  holding: holding,
);

Figure _f(Mood m) => _friend.withMood(m);

const _jebena = PlacedProp(Prop.jebena, Offset(0.52, 0.69), size: 0.07);

final youngWomenStory = Story(
  id: 'young-women',
  // Stand-in cover until dedicated shelf art exists: the Adult mode picture.
  coverImage: 'assets/images/hiwot_cover.jpg',
  shelf: const ShelfInfo(
    minutes: 9,
    startImage: 'assets/images/hiwot_cover.jpg',
    eyebrow: Tx(
      am: 'የፍቅር ግንኙነት · ጓደኛዋ',
      en: 'Dating · Her friend',
      om: 'Jaalala · Hiriyaa ishee',
      ti: 'ፍቕሪ · መሓዛኣ',
    ),
    title: Tx(
      am: 'የሕይወት አዲስ ፍቅር',
      en: "Hiwot's new love",
      om: 'Jaalala haaraa Hiwot',
      ti: 'ሓድሽ ፍቕሪ ሕይወት',
    ),
    blurb: Tx(
      am: 'በጣም ደስተኛ ትመስላለች። ታዲያ ለምን የሆነ ነገር ትክክል አይመስልም?',
      en: 'She seems so happy. So why does it feel off?',
      om: 'Baay\'ee gammadduu fakkaatti. Yoos maaliif wanti tokko sirrii hin fakkaanne?',
      ti: 'ኣዝያ ሕጉስቲ ትመስል። ደሓር ስለምንታይ ሓደ ነገር ጌጋ ይመስል?',
    ),
    role: Tx(
      am: 'እርስዎ የሕይወት የቅርብ ጓደኛ ነዎት።',
      en: "You are Hiwot's best friend.",
      om: 'Ati hiriyaa dhiyoo Hiwot ti.',
      ti: 'ንስኹም ቀረባ መሓዛ ሕይወት ኢኹም።',
    ),
    intro: Tx(
      am: 'አዲስ ሰው አግኝታለች፤ ሁሉም ፍጹም ነው ይላሉ። በሶስት ክፍሎች በጥንቃቄ ይመልከቱ፤ እርስዎ ምን እንደሚያደርጉ ይወስኑ።',
      en: "She's met someone new, and everyone says he's perfect. Over three parts, watch closely and decide what you would do.",
      om: "Nama haaraa argatteetti, hundi isaa guutuu dha jedhu. Kutaalee sadii keessatti of eeggannoon ilaaliitii maal akka gootu murteessi.",
      ti: 'ሓድሽ ሰብ ረኺባ፤ ኩሉ ሰብ ፍጹም እዩ ይብል። ኣብ ሰለስተ ክፍልታት ብጥንቃቐ ተዓዘቡ፤ እንታይ ከም ትገብሩ ወስኑ።',
    ),
    note: Tx(
      am: 'ይህ ታሪክ በፍቅር ግንኙነት ውስጥ ስላለ ቁጥጥር ነው። ጥቃት ይጠቀሳል እንጂ አይታይም። በማንኛውም ጊዜ ማቆም ወይም መውጣት ይችላሉ።',
      en: 'This story is about control in a relationship. Violence is talked about but never shown. You can pause or leave at any time.',
      om: "Seenaan kun waa'ee to'annaa hariiroo jaalalaa keessaa ti. Miidhaan ni dubbatama malee hin agarsiifamu. Yeroo kamiyyuu dhaabuu ykn bahuu dandeessa.",
      ti: 'እዚ ዛንታ ብዛዕባ ቁጽጽር ኣብ ርክብ ፍቕሪ እዩ። ዓመጽ ይጥቀስ እምበር ኣይርአን። ኣብ ዝኾነ ግዜ ደው ከተብሉ ወይ ክትወጹ ትኽእሉ ኢኹም።',
    ),
  ),
  kind: StoryKind.youngWomen,
  // One fixed avatar colour per character, from the app palette: a soft
  // tint behind a darker letter.
  cast: const [
    CastMember(
      'hiwot',
      Tx(am: 'ሕይወት', en: 'Hiwot', om: 'Hiwot', ti: 'ሕይወት'),
      Color(0xFF4A2340), // brand plum
      tint: Color(0xFFF3E9EF),
    ),
    CastMember(
      'dawit',
      Tx(am: 'ዳዊት', en: 'Dawit', om: 'Daawit', ti: 'ዳዊት'),
      Color(0xFF7A5A3A), // warm brown
      tint: Color(0xFFE8DCC8),
    ),
    CastMember(
      'friend',
      Tx(am: 'እርስዎ', en: 'You', om: 'Ati', ti: 'ንስኹም'),
      Color(0xFF9A4B12), // warm orange
      tint: Color(0xFFFDEBD8),
    ),
    CastMember(
      'meron',
      Tx(am: 'ሜሮን', en: 'Meron', om: 'Meroon', ti: 'ሜሮን'),
      Color(0xFF1F6B47), // care green
      tint: Color(0xFFEAF6EF),
    ),
    CastMember(
      'mother',
      Tx(am: 'የሕይወት እናት', en: "Hiwot's mum", om: 'Haadha Hiwot', ti: 'ኣደ ሕይወት'),
      Color(0xFF6E5E68), // soft ink
      tint: Color(0xFFF0E3EE),
    ),
  ],
  wordsToKeep: const [
    Tx(
      am: 'አምንሻለሁ። ያንቺ ጥፋት አይደለም።',
      en: "I believe you. It's not your fault.",
      om: 'Sin amana. Yakka kee miti.',
      ti: 'እኣምነኪ እየ። ጌጋኺ ኣይኮነን።',
    ),
    Tx(
      am: 'ፍቅር ያምናል እንጂ አይቆጣጠርም።',
      en: "Love trusts. It doesn't control.",
      om: 'Jaalalli ni amana malee hin to\'atu.',
      ti: 'ፍቕሪ ይኣምን እምበር ኣይቆጻጸርን።',
    ),
    Tx(
      am: 'ደህንነትና ነጻነት ሊሰማኝ ይገባል።',
      en: 'I deserve to feel safe and free.',
      om: 'Nageenyaa fi bilisummaan natti dhaga\'amuu qaba.',
      ti: 'ውሕስነትን ናጽነትን ክስምዓኒ ይግባእ።',
    ),
  ],
  chapters: [
    // ---------------------------------------------------------- Chapter 1
    Chapter(
      translated: const {Lang.om, Lang.ti},
      title: const Tx(am: 'ስልኩ', en: 'The phone', om: 'Bilbila', ti: 'እቲ ስልኪ'),
      contentNote: const Tx(
        am: 'ይህ ምዕራፍ የፍቅር ጓደኛ ስልክ ሲፈትሽ እና ፍቅርን እንደ ጫና ሲጠቀም ያሳያል።',
        en: "This chapter shows a partner checking someone's phone and using love as pressure.",
        om: 'Boqonnaan kun michuun jaalalaa bilbila namaa yeroo sakatta\'uu fi jaalala akka dhiibbaatti yeroo fayyadamu agarsiisa.',
        ti: 'እዚ ምዕራፍ መሓዛ ፍቕሪ ስልኪ ክፍትሽን ፍቕሪ ከም ጸቕጢ ክጥቀምን የርኢ።',
      ),
      beats: [
        NarrationBeat(
          Scene(
            Place.cafe,
            figures: [_s(Mood.happy), _d(Mood.happy)],
            props: const [_jebena],
          ),
          const [
            Line(
              Tx(
                am: 'ሕይወት እና ዳዊት አብረው ከሆኑ ሶስት ወር ሆኗቸዋል። እሱ ያስቃታል።',
                en: 'Hiwot and Dawit have been together for three months. He makes her laugh.',
                om: 'Hiwotii fi Daawit erga wal jaalatanii ji\'a sadii ta\'eera. Inni ishee kolfisiisa.',
                ti: 'ሕይወትን ዳዊትን ካብ ዝፋቐሩ ሰለስተ ወርሒ ኮይኑ። ንሱ የስሕቓ።',
              ),
            ),
            Line(
              speaker: 'dawit',
              Tx(
                am: 'ዛሬ በጣም ቆንጆ ሆነሻል። እኔ በጣም እድለኛ ነኝ።',
                en: "You look beautiful today. I'm so lucky.",
                om: 'Har\'a baay\'ee bareedde. Ani baay\'een carraa qaba.',
                ti: 'ሎሚ ኣዝኪ ጽብቕቲ ኢኺ። ኣነ ኣዝየ ዕድለኛ እየ።',
              ),
            ),
          ],
        ),
        NarrationBeat(
          Scene(
            Place.cafe,
            figures: [
              _s(Mood.worried, holding: Prop.phoneAlert),
              _d(Mood.angry),
            ],
            props: const [_jebena],
          ),
          const [
            Line(
              Tx(
                am: 'የሕይወት ስልክ ጮኸ። ከክፍል ጓደኛዋ የመጣ መልእክት ነው።',
                en: "Hiwot's phone buzzes. It's a message from a classmate.",
                om: 'Bilbilli Hiwot ni iyye. Ergaa hiriyaa daree ishee irraa dhufe dha.',
                ti: 'ስልኪ ሕይወት ደወለ። ካብ መሓዛ ክፍላ ዝመጸ መልእኽቲ እዩ።',
              ),
            ),
            Line(
              speaker: 'dawit',
              Tx(
                am: 'ማን ነው? ስልክሽን ስጪኝ። የምትወጂኝ ከሆነ የምትደብቂው ነገር የለም።',
                en: 'Who is that? Give me your phone. If you love me, you have nothing to hide.',
                om: 'Eenyu? Bilbila kee naaf kenni. Yoo na jaallatte, wanti ati dhoksitu hin jiru.',
                ti: 'መን እዩ? ስልክኺ ሃብኒ። እንተ ተፍቅርኒ፣ እትሓብእዮ ነገር የብልኪን።',
              ),
            ),
            Line(
              speaker: 'hiwot',
              Tx(
                am: 'የክፍል ጓደኛዬ ሜሮን ብቻ ናት…',
                en: "It's just Meron from class…",
                om: 'Meroon hiriyaa daree koo qofa…',
                ti: 'ሜሮን መሓዛ ክፍለይ ጥራይ እያ…',
              ),
            ),
          ],
        ),
        NoticeBeat(
          scene: Scene(
            Place.cafe,
            figures: [
              _s(Mood.worried),
              _d(Mood.angry, holding: Prop.phone),
            ],
            props: const [_jebena],
          ),
          items: const [
            NoticeItem(
              speaker: 'dawit',
              isOff: true,
              text: Tx(
                am: 'ስልክሽን ስጪኝ።',
                en: 'Give me your phone.',
                om: 'Bilbila kee naaf kenni.',
                ti: 'ስልክኺ ሃብኒ።',
              ),
              why: Tx(
                am: 'የሌላ ሰው ስልክ መውሰድ ቁጥጥር ነው እንጂ ፍቅር አይደለም።',
                en: "Taking someone's phone is control, not love.",
                om: 'Bilbila nama biraa fudhachuun to\'annoo dha malee jaalala miti.',
                ti: 'ስልኪ ካልእ ሰብ ምውሳድ ቁጽጽር እዩ እምበር ፍቕሪ ኣይኮነን።',
              ),
            ),
            NoticeItem(
              speaker: 'dawit',
              isOff: false,
              text: Tx(
                am: 'ዛሬ በጣም ቆንጆ ሆነሻል።',
                en: 'You look beautiful today.',
                om: 'Har\'a baay\'ee bareedde.',
                ti: 'ሎሚ ኣዝኪ ጽብቕቲ ኢኺ።',
              ),
              why: Tx(
                am: 'ደግ ሙገሳ ብቻውን የማስጠንቀቂያ ምልክት አይደለም።',
                en: 'A kind compliment on its own is not a warning sign.',
                om: 'Faarsaan gaariin qofaa isaa mallattoo akeekkachiisaa miti.',
                ti: 'ሕያዋይ ናእዳ ንበይኑ ምልክት መጠንቀቕታ ኣይኮነን።',
              ),
            ),
            NoticeItem(
              speaker: 'dawit',
              isOff: true,
              text: Tx(
                am: 'የምትወጂኝ ከሆነ የምትደብቂው ነገር የለም።',
                en: 'If you love me, you have nothing to hide.',
                om: 'Yoo na jaallatte, wanti ati dhoksitu hin jiru.',
                ti: 'እንተ ተፍቅርኒ፣ እትሓብእዮ ነገር የብልኪን።',
              ),
              why: Tx(
                am: 'እዚህ ላይ ፍቅር እንደ ጫና እየዋለ ነው።',
                en: 'Here, love is being used as pressure.',
                om: 'Asitti jaalalli akka dhiibbaatti itti fayyadamamaa jira.',
                ti: 'ኣብዚ ፍቕሪ ከም ጸቕጢ ይጥቀሙሉ ኣለዉ።',
              ),
            ),
          ],
          feelings: const {Feeling.worried, Feeling.scared, Feeling.confused},
          feelingWhy: const Tx(
            am: 'ከፍቅረኛ ጋር ሲሆኑ ጭንቀት ወይም ግራ መጋባት መሰማቱ ሊደመጥ የሚገባው ምልክት ነው።',
            en: 'Feeling worried or confused around a partner is a signal worth listening to.',
            om: 'Michuu jaalalaa bira yeroo jirtu yaaddoo ykn burjaaja\'uun sitti dhaga\'amuun mallattoo dhaggeeffatamuu qabu dha.',
            ti: 'ምስ መሓዛ ፍቕሪ ክትህልዉ ከለኹም ጭንቀት ወይ ምድንጋር ምስማዕ ክስማዕ ዘለዎ ምልክት እዩ።',
          ),
        ),
        const CareControlBeat(
          control: Tx(
            am: 'ስልክሽን ስጪኝ። የምትወጂኝ ከሆነ የምትደብቂው ነገር የለም።',
            en: 'Give me your phone. If you love me, you have nothing to hide.',
            om: 'Bilbila kee naaf kenni. Yoo na jaallatte, wanti ati dhoksitu hin jiru.',
            ti: 'ስልክኺ ሃብኒ። እንተ ተፍቅርኒ፣ እትሓብእዮ ነገር የብልኪን።',
          ),
          care: Tx(
            am: 'ስልክሽ የአንቺ ነው። አምንሻለሁ።',
            en: 'Your phone is yours. I trust you.',
            om: 'Bilbilli kee kan kee ti. Sin amana.',
            ti: 'ስልክኺ ናትኪ እዩ። እኣምነኪ እየ።',
          ),
        ),
        NarrationBeat(
          Scene(Place.street, figures: [_s(Mood.worried), _f(Mood.neutral)]),
          const [
            Line(
              Tx(
                am: 'ቆየት ብሎ ሕይወት ከቅርብ ጓደኛዋ ጋር ወደ ቤት ትሄዳለች። ያ ጓደኛ እርስዎ ነዎት።',
                en: 'Later, Hiwot walks home with her best friend. That friend is you.',
                om: 'Booda, Hiwot hiriyaa ishee dhiyoo wajjin gara manaa deemti. Hiriyaan sun si\'i.',
                ti: 'ድሕሪኡ ሕይወት ምስ ቀረባ መሓዛኣ ናብ ገዛ ትኸይድ። እታ መሓዛ ንስኹም ኢኹም።',
              ),
            ),
            Line(
              speaker: 'hiwot',
              Tx(
                am: 'ዳዊት መልእክቶቼን በሙሉ አነበበ። ስለሚያስብልኝ ነው ይላል። ምናልባት ትክክል ይሆን?',
                en: "Dawit read all my messages. He says it's because he cares. Maybe he's right?",
                om: 'Daawit ergaawwan koo hunda dubbise. Waan naaf yaaduuf jedha. Tarii inni sirrii ta\'a laata?',
                ti: 'ዳዊት ኩሉ መልእኽትታተይ ኣንቢቡ። ስለ ዝሓልየለይ እዩ ይብል። ምናልባት ሓቁ ይኸውን?',
              ),
            ),
          ],
        ),
        ChoiceBeat(
          scene: Scene(
            Place.street,
            figures: [_s(Mood.worried), _f(Mood.neutral)],
          ),
          caption: const Tx(
            am: 'ወደ ቤት ሲሄዱ',
            en: 'The walk home',
            om: 'Karaa manaa',
            ti: 'መንገዲ ገዛ',
          ),
          prompt: const Tx(
            am: 'ለሕይወት ምን ይላሉ?',
            en: 'What do you say to Hiwot?',
            om: 'Hiwotiin maal jetta?',
            ti: 'ንሕይወት እንታይ ትብልዋ?',
          ),
          options: const [
            ReplyOption(
              trust: -15,
              moods: {'hiwot': Mood.sad},
              approach: ReplyApproach.confront,
              label: Tx(
                am: 'እንድትተወው መንገር',
                en: 'Tell her to leave',
                om: 'Akka isa dhiistu itti himi',
                ti: 'ክትገድፎ ንገርዋ',
              ),
              text: Tx(
                am: 'ለምን እንዲህ እንዲያደርግ ትፈቅጃለሽ? በቃ ተዪው።',
                en: 'Why do you let him do that? Just leave him.',
                om: 'Maaliif akkas akka godhu heyyamta? Dhiisi isa.',
                ti: 'ስለምንታይ ከምኡ ክገብር ተፍቅድሉ? ግደፍዮ ጥራይ።',
              ),
              reaction: Line(
                speaker: 'hiwot',
                Tx(
                  am: 'እንደማትረጂኝ አውቅ ነበር።',
                  en: "I knew you wouldn't understand.",
                  om: 'Akka na hin hubanne nan beeka ture.',
                  ti: 'ከም ዘይትርድእኒ ፈሊጠ ነይረ።',
                ),
              ),
            ),
            ReplyOption(
              trust: 20,
              moods: {'hiwot': Mood.relieved, 'friend': Mood.happy},
              approach: ReplyApproach.listen,
              label: Tx(
                am: 'ስሜቷን መጠየቅ',
                en: 'Ask how she feels',
                om: "Akkam akka itti dhaga'amu gaafadhu",
                ti: 'ስምዒታ ሕተትዋ',
              ),
              text: Tx(
                am: 'ያ ከባድ ይመስላል። እንዴት ተሰማሽ?',
                en: 'That sounds hard. How did it make you feel?',
                om: 'Sun ulfaataa fakkaata. Akkam sitti dhaga\'ame?',
                ti: 'እዚ ከቢድ ይመስል። ከመይ ተሰሚዑኪ?',
              ),
              reaction: Line(
                speaker: 'hiwot',
                Tx(
                  am: 'እውነቱን ለመናገር… ፈርቻለሁ። ስለጠየቅሽኝ አመሰግናለሁ።',
                  en: 'Honestly… scared. Thank you for asking.',
                  om: 'Dhugaa dubbachuuf… sodaadheera. Waan na gaafatteef galatoomi.',
                  ti: 'ሓቂ ንምዝራብ… ፈሪሐ። ስለ ዝሓተትክኒ የቐንየለይ።',
                ),
              ),
            ),
            ReplyOption(
              trust: -5,
              moods: {'hiwot': Mood.confused},
              approach: ReplyApproach.normalise,
              label: Tx(
                am: 'የተለመደ ነው ማለት',
                en: "Say it's normal",
                om: 'Baratamaa dha jedhi',
                ti: 'ልሙድ እዩ በሉ',
              ),
              text: Tx(
                am: 'ሁሉም ወንድ ጓደኞች እንደዚህ ናቸው። የተለመደ ነው።',
                en: "All boyfriends are like that. It's normal.",
                om: 'Michoonni jaalalaa hundi akkasuma. Kun baratamaa dha.',
                ti: 'ኩሎም ኣፍቀርቲ ከምኡ እዮም። ልሙድ እዩ።',
              ),
              reaction: Line(
                speaker: 'hiwot',
                Tx(
                  am: 'እውነት? ታዲያ ለምን እንዲህ መጥፎ ስሜት ይሰማኛል?',
                  en: 'Is it? Then why do I feel so bad?',
                  om: 'Dhuguma? Yoos maaliif akkas natti hammaata?',
                  ti: 'ብሓቂ? ደሓር ስለምንታይ ከምዚ ሕማቕ ይስምዓኒ?',
                ),
              ),
            ),
          ],
        ),
        UnlockBeat(
          minTrust: 15,
          scene: Scene(
            Place.street,
            figures: [_s(Mood.relieved), _f(Mood.happy)],
          ),
          lines: const [
            Line(
              speaker: 'hiwot',
              Tx(
                am: 'ሌላም አለ። ያለሁበትን ቦታ ሁልጊዜ ማየት ይፈልጋል። ካጠፋሁት ይናደዳል።',
                en: "There's more. He wants to see my location all the time. He gets angry if I turn it off.",
                om: 'Kan biraas jira. Bakka ani jiru yeroo hunda arguu barbaada. Yoon cufe ni aara.',
                ti: 'ካልእ እውን ኣሎ። ዘለኹዎ ቦታ ኩሉ ግዜ ክርኢ ይደሊ። እንተ ኣጥፊአዮ ይሓርቕ።',
              ),
            ),
            Line(
              Tx(
                am: 'ስላዳመጡ፣ ሕይወት ተጨማሪ ነገር አካፈለች። መደመጥ ሰዎች እንዲናገሩ ያግዛል።',
                en: 'Because you listened, Hiwot told you more. Feeling heard helps people speak up.',
                om: 'Waan dhaggeeffatteef, Hiwot waan dabalataa siif himte. Dhaga\'amuun namoonni akka dubbatan gargaara.',
                ti: 'ስለ ዝሰማዕኩምዋ፣ ሕይወት ተወሳኺ ነገር ኣካፈለት። ምስማዕ ሰባት ክዛረቡ ይሕግዝ።',
              ),
            ),
          ],
        ),
      ],
    ),

    // ---------------------------------------------------------- Chapter 2
    Chapter(
      title: const Tx(am: 'ጓደኞች', en: 'Friends'),
      contentNote: const Tx(
        am: 'ይህ ምዕራፍ ቅናትን እና ፍቅረኛ ሕይወትን ከጓደኞቿ ሲያርቃት ያሳያል፤ ክንድን አጥብቆ መያዝንም ይጠቅሳል።',
        en: 'This chapter shows jealousy and a partner keeping someone away from friends. It mentions grabbing someone\'s arm.',
      ),
      beats: [
        NarrationBeat(
          Scene(
            Place.home,
            figures: [_s(Mood.worried, holding: Prop.phone, x: 0.5)],
          ),
          const [
            Line(
              Tx(
                am: 'ቅዳሜ የእርስዎ የልደት በዓል ነው። ሕይወት መምጣት ትፈልጋለች።',
                en: 'Saturday is your birthday party. Hiwot wants to come.',
              ),
            ),
            Line(
              speaker: 'dawit',
              message: true,
              Tx(
                am: 'እነሱ አያስፈልጉሽም። ጓደኞችሽ መጥፎ ተጽዕኖ ያሳድሩብሻል። ከእኔ ጋር ሁኚ።',
                en: "You don't need them. Your friends are a bad influence. Stay with me.",
              ),
            ),
          ],
        ),
        NarrationBeat(
          Scene(
            Place.home,
            figures: [_s(Mood.sad, holding: Prop.phone, x: 0.5)],
          ),
          const [
            Line(
              Tx(
                am: 'ሕይወት መምጣቷን ሰረዘች። እንደገና። በዚህ ወር ለሶስተኛ ጊዜ ነው።',
                en: "Hiwot cancels. Again. It's the third time this month.",
              ),
            ),
            Line(
              speaker: 'hiwot',
              Tx(
                am: 'ይቅርታ… ያለ እሱ ስወጣ ዳዊት ይከፋዋል።',
                en: "I'm sorry… Dawit gets upset when I go out without him.",
              ),
            ),
          ],
        ),
        NoticeBeat(
          scene: Scene(
            Place.home,
            figures: [_s(Mood.worried, x: 0.36)],
            props: const [
              PlacedProp(
                Prop.phoneAlert,
                Offset(0.7, 0.5),
                size: 0.16,
                badge: '15',
              ),
            ],
          ),
          items: const [
            NoticeItem(
              isOff: true,
              spotAt: Offset(0.7, 0.5),
              text: Tx(
                am: 'ከዳዊት 15 ያመለጡ ጥሪዎች',
                en: '15 missed calls from Dawit',
              ),
              why: Tx(
                am: 'አንድን ሰው ለመከታተል ደጋግሞ መደወል የመቆጣጠሪያ መንገድ ነው።',
                en: 'Calling again and again to check on someone is a way of controlling them.',
              ),
            ),
            NoticeItem(
              speaker: 'meron',
              isOff: false,
              text: Tx(am: 'ሕይወት፣ ናፍቀሽናል!', en: 'We miss you, Hiwot!'),
              why: Tx(
                am: 'ጓደኞች መፈለጋቸው እንክብካቤ ነው።',
                en: 'Friends reaching out is care.',
              ),
            ),
            NoticeItem(
              speaker: 'dawit',
              isOff: true,
              text: Tx(am: 'እነሱ አያስፈልጉሽም።', en: "You don't need them."),
              why: Tx(
                am: 'አንድን ሰው ከጓደኞቹ ማራቅ ማግለል ነው፤ የተለመደ የማስጠንቀቂያ ምልክት ነው።',
                en: 'Cutting someone off from friends is isolation, a common warning sign.',
              ),
            ),
          ],
          feelings: const {Feeling.sad, Feeling.worried, Feeling.confused},
          feelingWhy: const Tx(
            am: 'ከጓደኞች መራቅ ብቸኝነትና ሀዘን ሊያስከትል ይችላል።',
            en: 'Losing time with friends can make someone feel lonely and sad.',
          ),
        ),
        const CareControlBeat(
          control: Tx(
            am: 'ጓደኞችሽ አያስፈልጉሽም። ከእኔ ጋር ሁኚ።',
            en: "You don't need your friends. Stay with me.",
          ),
          care: Tx(
            am: 'ሂጂ ከጓደኞችሽ ጋር ተደሰቺ! ከፈለግሽ በኋላ ንገሪኝ።',
            en: 'Go and have fun with your friends! Tell me about it later if you want.',
          ),
        ),
        NarrationBeat(
          Scene(Place.park, figures: [_s(Mood.sad), _f(Mood.neutral)]),
          const [
            Line(
              Tx(
                am: 'በመጨረሻ ሕይወት ልታገኝዎት መጣች። ከሃያ ደቂቃ በኋላ ዳዊት ደወለ፤ እሷም ቦርሳዋን አነሳች።',
                en: 'Hiwot finally comes to meet you. Twenty minutes later, Dawit calls, and she picks up her bag.',
              ),
            ),
            Line(
              speaker: 'hiwot',
              Tx(
                am: 'ይቅርታ፣ መሄድ አለብኝ። ከቆየሁ ይከፋዋል።',
                en: "Sorry, I have to go. He'll be upset if I stay.",
              ),
            ),
          ],
        ),
        ChoiceBeat(
          scene: Scene(Place.park, figures: [_s(Mood.sad), _f(Mood.neutral)]),
          image: 'assets/images/hiwot_leaving.jpg',
          caption: const Tx(am: 'ቀድማ እየሄደች ነው', en: "She's leaving early"),
          prompt: const Tx(am: 'ምን ያደርጋሉ?', en: 'What do you do?'),
          options: const [
            ReplyOption(
              trust: -10,
              moods: {'hiwot': Mood.sad},
              approach: ReplyApproach.confront,
              label: Tx(am: 'እውነቱን መንገር', en: 'Tell her the truth'),
              text: Tx(
                am: 'ሕይወት፣ ይሄ ፍቅር አይደለም። እየተቆጣጠረሽ ነው።',
                en: "Hiwot, this isn't love. He's controlling you.",
              ),
              reaction: Line(
                speaker: 'hiwot',
                Tx(
                  am: 'አንቺ እንደ እኔ አታውቂውም። መሄድ አለብኝ።',
                  en: "You don't know him like I do. I have to go.",
                ),
              ),
            ),
            ReplyOption(
              trust: 20,
              moods: {'hiwot': Mood.relieved, 'friend': Mood.happy},
              approach: ReplyApproach.gentle,
              label: Tx(am: 'በእርጋታ ማስተዋል', en: 'Notice gently'),
              text: Tx(
                am: 'ሂጂ፣ ችግር የለውም። ሲደውል የተጨነቅሽ ትመስዪ ነበር። ማውራት በፈለግሽ ጊዜ እዚህ ነኝ።',
                en: "Go, it's okay. You seemed worried when he called. I'm here whenever you want to talk.",
              ),
              reaction: Line(
                speaker: 'hiwot',
                Tx(
                  am: '…አመሰግናለሁ። ማንም ያስተዋለ አልመሰለኝም ነበር።',
                  en: '…Thank you. I didn\'t think anyone noticed.',
                ),
              ),
            ),
            ReplyOption(
              trust: -5,
              moods: {'hiwot': Mood.sad},
              approach: ReplyApproach.letPass,
              spoken: false,
              label: Tx(am: 'ዝም ብሎ ማለፍ', en: 'Let it pass'),
              text: Tx(
                am: 'ፈገግ ብለው ይሸኟታል፤ በሚቀጥለው ጊዜ ወሬውን ይቀይራሉ።',
                en: 'Smile, wave her off, and change the subject next time.',
              ),
              reaction: Line(
                Tx(
                  am: 'ሕይወት ሄደች። ማንም ስለ ጉዳዩ አላነሳም፤ እሷም ትንሽ ብቸኝነት ተሰማት።',
                  en: 'Hiwot leaves. Nobody mentions it, and she feels a little more alone.',
                ),
              ),
            ),
            ReplyOption(
              trust: -15,
              moods: {'hiwot': Mood.scared},
              approach: ReplyApproach.callFamily,
              label: Tx(am: 'እናቷን መደወል', en: 'Call her mother'),
              text: Tx(
                am: 'እማዬ እንድትመክራት እጠይቃታለሁ።',
                en: "I'll ask Emaye to talk some sense into her.",
              ),
              reaction: Line(
                speaker: 'hiwot',
                Tx(
                  am: 'ለእናቴ ነገርሽ? እባክሽ ተዪ። እሱ ካወቀ ይብሳል።',
                  en: "You told my mum? Please don't. If he finds out, it'll be worse.",
                ),
              ),
            ),
          ],
        ),
        UnlockBeat(
          minTrust: 30,
          scene: Scene(Place.park, figures: [_s(Mood.sad), _f(Mood.worried)]),
          lines: const [
            Line(
              speaker: 'hiwot',
              Tx(
                am: 'ባለፈው ሳምንት ልሄድ ስል ክንዴን አጥብቆ ያዘኝ። ለማንም አልነገርኩም።',
                en: "Last week he grabbed my arm hard when I wanted to leave. I haven't told anyone.",
              ),
            ),
            Line(
              Tx(
                am: 'ሕይወት ከባድ ነገር አምናዎት ነገረችዎት። አጥብቆ መያዝ ጥቃት ነው፤ በፍጹም የእሷ ጥፋት አይደለም።',
                en: 'Hiwot trusted you with something serious. Grabbing is violence, and it is never her fault.',
              ),
            ),
          ],
        ),
      ],
    ),

    // ---------------------------------------------------------- Chapter 3
    Chapter(
      title: const Tx(am: 'ቀጣዩ እርምጃ', en: 'Her next step'),
      contentNote: const Tx(
        am: 'ይህ ምዕራፍ ፍቅረኛ ገንዘብን ሲቆጣጠር ያሳያል፤ ፍርሃትንም ይጠቅሳል። በእርዳታ ማግኛ መንገዶች ይጠናቀቃል።',
        en: 'This chapter shows a partner controlling money and mentions fear. It ends with ways to get help.',
      ),
      beats: [
        NarrationBeat(
          Scene(
            Place.street,
            figures: [
              _s(Mood.happy, holding: Prop.money),
              _d(Mood.angry),
            ],
          ),
          const [
            Line(
              Tx(
                am: 'ሕይወት በካፌው ከምትሰራው ስራ የመጀመሪያ ደሞዟን ተቀበለች።',
                en: 'Hiwot got her first salary from her job at the café.',
              ),
            ),
            Line(
              speaker: 'dawit',
              Tx(
                am: 'ገንዘቡን ስጪኝ። የሚያስፈልግሽን እኔ እወስናለሁ። ያንን ስራም አቁሚ።',
                en: "Give the money to me. I'll decide what you need. And quit that job.",
              ),
            ),
          ],
        ),
        NoticeBeat(
          scene: Scene(
            Place.street,
            figures: [
              _mother.withMood(Mood.happy),
              _s(Mood.scared, holding: Prop.money, x: 0.45),
              _d(Mood.angry),
            ],
          ),
          items: const [
            NoticeItem(
              speaker: 'mother',
              isOff: false,
              text: Tx(am: 'በአንቺ በጣም እኮራለሁ!', en: "I'm so proud of you!"),
              why: Tx(
                am: 'የሰውን ስኬት አብሮ ማክበር እንክብካቤ ነው።',
                en: "Celebrating someone's success is care.",
              ),
            ),
            NoticeItem(
              speaker: 'dawit',
              isOff: true,
              text: Tx(am: 'ገንዘቡን ስጪኝ።', en: 'Give the money to me.'),
              why: Tx(
                am: 'የሌላ ሰው ገንዘብ መውሰድ ነጻነቱን መንጠቅ ነው።',
                en: "Taking someone's money takes away their freedom.",
              ),
            ),
            NoticeItem(
              speaker: 'dawit',
              isOff: true,
              text: Tx(
                am: 'የሚያስፈልግሽን እኔ እወስናለሁ።',
                en: "I'll decide what you need.",
              ),
              why: Tx(
                am: 'ሳይጠይቁ ለሌላ ሰው መወሰን ቁጥጥር ነው።',
                en: 'Making decisions for someone, without asking, is control.',
              ),
            ),
          ],
          feelings: const {Feeling.scared, Feeling.worried, Feeling.sad},
          feelingWhy: const Tx(
            am: 'ፍቅረኛን መፍራት ከባድ ምልክት ነው። ደህንነት ሊሰማዎት ይገባል።',
            en: 'Being afraid of a partner is a serious sign. Everyone deserves to feel safe.',
          ),
        ),
        const CareControlBeat(
          control: Tx(
            am: 'ገንዘብሽን ስጪኝ። እኔ እወስናለሁ። ስራሽን አቁሚ።',
            en: "Give me your money. I'll decide. Quit that job.",
          ),
          care: Tx(
            am: 'ገንዘቡም ስራውም የአንቺ ነው። በአንቺ እኮራለሁ።',
            en: "It's your money and your job. I'm proud of you.",
          ),
        ),
        NarrationBeat(
          Scene(Place.night, figures: [_s(Mood.worried), _f(Mood.neutral)]),
          const [
            Line(
              speaker: 'hiwot',
              Tx(
                am: 'እርዳታ የሚያስፈልገኝ ይመስለኛል። ግን ፈርቻለሁ፤ ከየት እንደምጀምር አላውቅም።',
                en: "I think I need help. But I'm scared, and I don't know where to start.",
              ),
            ),
          ],
        ),
        ChoiceBeat(
          scene: Scene(
            Place.night,
            figures: [_s(Mood.worried), _f(Mood.neutral)],
          ),
          caption: const Tx(am: 'እርዳታ ትፈልጋለች', en: 'She asks for help'),
          prompt: const Tx(am: 'ምን ይላሉ?', en: 'What do you say?'),
          options: const [
            ReplyOption(
              trust: 20,
              moods: {'hiwot': Mood.relieved, 'friend': Mood.happy},
              approach: ReplyApproach.support,
              label: Tx(am: 'አብሮ መሆን', en: 'Stand with her'),
              text: Tx(
                am: 'አምንሻለሁ። ያንቺ ጥፋት አይደለም። አማራጮችን አብረን እንይ?',
                en: "I believe you. It's not your fault. Want to look at some options together?",
              ),
              reaction: Line(
                speaker: 'hiwot',
                Tx(am: 'አዎ። አብረን። አመሰግናለሁ።', en: 'Yes. Together. Thank you.'),
              ),
            ),
            ReplyOption(
              trust: -10,
              moods: {'hiwot': Mood.scared},
              approach: ReplyApproach.confront,
              label: Tx(am: 'ወደ ፖሊስ መላክ', en: 'Send her to the police'),
              text: Tx(
                am: 'አሁኑኑ ወደ ፖሊስ መሄድ አለብሽ!',
                en: 'You have to go to the police right now!',
              ),
              reaction: Line(
                speaker: 'hiwot',
                Tx(
                  am: 'ለዚያ ገና ዝግጁ አይደለሁም። እባክሽ አታስገድጂኝ።',
                  en: "I'm not ready for that. Please don't push me.",
                ),
              ),
            ),
            ReplyOption(
              trust: -15,
              moods: {'hiwot': Mood.sad},
              approach: ReplyApproach.normalise,
              label: Tx(am: 'እንድትታዘዘው መምከር', en: 'Tell her to give in'),
              text: Tx(
                am: 'ምናልባት የሚልሽን ብታደርጊ ይረጋጋ ይሆናል።',
                en: "Maybe if you do what he says, he'll calm down.",
              ),
              reaction: Line(
                speaker: 'hiwot',
                Tx(
                  am: 'ሞክሬዋለሁ። አይሰራም።',
                  en: "I've tried that. It doesn't work.",
                ),
              ),
            ),
          ],
        ),
        UnlockBeat(
          minTrust: 45,
          scene: Scene(
            Place.night,
            figures: [
              _s(Mood.relieved, holding: Prop.phone),
              _f(Mood.happy),
            ],
          ),
          lines: const [
            Line(
              speaker: 'hiwot',
              Tx(
                am: 'የእርዳታ መስመሩን አብረን እንደውል። "ቡና" ብዬ መልእክት ከላክሁልሽ እባክሽ ደውዪልኝ። ያ የእኛ ሚስጥራዊ ቃል ነው።',
                en: "Let's call the helpline together. And if I text you 'buna', please call me. That's our code word.",
              ),
            ),
            Line(
              Tx(
                am: 'ሚስጥራዊ ቃል ቀላል የደህንነት እቅድ ነው። ሕይወት ቀጣዩን እርምጃዋን በራሷ ፍጥነት መረጠች።',
                en: 'A code word is a simple safety plan. Hiwot chose her next step, at her own pace.',
              ),
            ),
          ],
        ),
        NarrationBeat(
          Scene(Place.night, figures: [_s(Mood.relieved), _f(Mood.happy)]),
          const [
            Line(
              Tx(
                am: 'የሕይወት ታሪክ ገና አላለቀም። ግን ከእንግዲህ ብቻዋን አይደለችም።',
                en: "Hiwot's story isn't over. But she is not alone anymore.",
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
