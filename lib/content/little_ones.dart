import 'dart:ui';

import 'meron.dart';
import 'models.dart';

// "Little Ones" shelf: four short stories, read together by a child and a
// grown-up. Liya is the guide on the shelf. Picked from the Kids shelf:
//   1. Meron and the sweet secret (the team's story, lib/content/meron.dart):
//                            a worrying secret, and telling a trusted grown-up
//   2. The hug               body autonomy: choosing your own hello
//   3. Tell a grown-up       trusted grown-ups; No, Go, Tell
//   4. Everyone can play     inclusion: nobody is left out for being a girl
//
// Content and translations are a first draft for review by child-protection
// specialists and native speakers before release.

/// Card illustrations for the Kids shelf. Drop the artwork into
/// assets/images/ with these names; until then a placeholder is shown.
abstract final class LittleOnesArt {
  static const hug = 'assets/images/story_hug.jpg';
  static const secret = 'assets/images/story_secret.jpg';
  static const tell = 'assets/images/story_tell.jpg';
  static const play = 'assets/images/story_play.jpg';
}

Figure _liya(Mood m, {double x = 0.4, Prop? holding}) => Figure(
  id: 'liya',
  x: x,
  child: true,
  skin: Skin.warm,
  outfit: const Color(0xFF26A69A),
  hair: Hair.braids,
  mood: m,
  holding: holding,
);

Figure _mama(Mood m, {double x = 0.68}) => Figure(
  id: 'mama',
  x: x,
  skin: Skin.brown,
  outfit: const Color(0xFFEC407A),
  hair: Hair.scarf,
  dress: true,
  mood: m,
);

Figure _auntie(Mood m) => Figure(
  id: 'auntie',
  x: 0.2,
  skin: Skin.deep,
  outfit: const Color(0xFF7CB342),
  hair: Hair.scarf,
  dress: true,
  mood: m,
);

Figure _shopkeeper(Mood m) => Figure(
  id: 'shopkeeper',
  x: 0.68,
  skin: Skin.deep,
  outfit: const Color(0xFFECEFF1),
  mood: m,
);

Figure _abel(Mood m, {double x = 0.62}) => Figure(
  id: 'abel',
  x: x,
  child: true,
  skin: Skin.deep,
  outfit: const Color(0xFFFDD835),
  mood: m,
);

Figure _teacher(Mood m) => Figure(
  id: 'teacher',
  x: 0.84,
  skin: Skin.light,
  outfit: const Color(0xFF7E57C2),
  hair: Hair.bun,
  dress: true,
  mood: m,
);

Figure _yonas(Mood m) => Figure(
  id: 'yonas',
  x: 0.66,
  child: true,
  skin: Skin.brown,
  outfit: const Color(0xFF90CAF9),
  mood: m,
);

Figure _kid(Mood m) => Figure(
  id: 'kid',
  x: 0.14,
  child: true,
  skin: Skin.light,
  outfit: const Color(0xFFFFB74D),
  hair: Hair.puffs,
  dress: true,
  mood: m,
);

final littleOnesStory = Story(
  id: 'little-ones',
  kind: StoryKind.littleOnes,
  protagonist: 'liya',
  // Recordings: assets/audio/kids/<language>/. English, for now, is Liya
  // on the shelf (made with ElevenLabs; see tool/voiceover/).
  voiceFolder: 'assets/audio/kids',
  voiced: const {Lang.en},
  cast: const [
    CastMember(
      'liya',
      Tx(am: 'ሊያ', en: 'Liya', om: 'Liyaa', ti: 'ሊያ'),
      Color(0xFF26A69A),
    ),
    CastMember(
      'mama',
      Tx(am: 'እማማ', en: 'Mama', om: 'Haadha', ti: 'ማማ'),
      Color(0xFFEC407A),
    ),
    CastMember(
      'auntie',
      Tx(am: 'አክስት', en: 'Auntie', om: 'Adaadaa', ti: 'ሓትኖ'),
      Color(0xFF7CB342),
    ),
    CastMember(
      'shopkeeper',
      Tx(am: 'ባለ ሱቅ', en: 'Shopkeeper', om: 'Abbaa suuqii', ti: 'ዋና ድኳን'),
      Color(0xFF8D6E63),
    ),
    CastMember(
      'abel',
      Tx(am: 'አቤል', en: 'Abel', om: 'Abeel', ti: 'ኣቤል'),
      Color(0xFFF9A825),
    ),
    CastMember(
      'teacher',
      Tx(am: 'መምህርት', en: 'Teacher', om: 'Barsiistuu', ti: 'መምህርት'),
      Color(0xFF7E57C2),
    ),
    CastMember(
      'yonas',
      Tx(am: 'ዮናስ', en: 'Yonas', om: 'Yoonaas', ti: 'ዮናስ'),
      Color(0xFF1E88E5),
    ),
    CastMember(
      'kid',
      Tx(am: 'ጓደኛ', en: 'A friend', om: 'Hiriyaa', ti: 'መሓዛ'),
      Color(0xFFFFB74D),
    ),
    CastMember(
      'meron',
      Tx(am: 'ሜሮን', en: 'Meron', om: 'Meeroon', ti: 'ሜሮን'),
      Color(0xFFE0A800),
    ),
    CastMember(
      'mum',
      Tx(am: 'እማዬ', en: 'Mum', om: 'Haadha', ti: 'ኣደ'),
      Color(0xFFD45D8C),
    ),
    CastMember(
      'neighbour',
      Tx(am: 'ጋሽ ከበደ', en: 'Gash Kebede', om: 'Obboo Kabbadaa', ti: 'ጋሽ ከበደ'),
      Color(0xFF8D7B6A),
    ),
  ],
  wordsToKeep: const [
    Tx(
      am: 'ሰውነቴ የእኔ ነው።',
      en: 'My body belongs to me.',
      om: 'Qaamni koo kan koo ti.',
      ti: 'ኣካላተይ ናተይ እዩ።',
    ),
    Tx(
      am: 'አይ በል፣ ራቅ፣ ንገር።',
      en: 'No, Go, Tell.',
      om: 'Lakki jedhi, Fagaadhu, Himi.',
      ti: 'ኣይፋል በል፣ ርሓቕ፣ ንገር።',
    ),
    Tx(
      am: 'ድንገተኛ ስጦታ ያስደስታል። መጥፎ ሚስጥር መነገር አለበት።',
      en: 'Surprises are happy. Bad secrets should be told.',
      om: 'Kennaan tasaa ni gammachiisa. Iccitiin hamaan himamuu qaba.',
      ti: 'ሃንደበት የሐጕስ። ሕማቕ ምስጢር ክንገር ኣለዎ።',
    ),
  ],
  chapters: [
    // --------------- Story 1: Meron and the sweet secret (team text)
    meronChapter,

    // ------------------------------------------------- Story 2: The hug
    Chapter(
      image: LittleOnesArt.hug,
      translated: const {Lang.om, Lang.ti},
      title: const Tx(am: 'እቅፉ', en: 'The hug', om: 'Hammachiisa', ti: 'ሕቖፋ'),
      practice: const Tx(
        am: 'ሰውነቴ የእኔ ነው።',
        en: 'My body belongs to me.',
        om: 'Qaamni koo kan koo ti.',
        ti: 'ኣካላተይ ናተይ እዩ።',
      ),
      discussion: const [
        Tx(
          am: 'ሰላም ማለት እንዴት ትወዳለህ/ሽ?',
          en: 'How do you like to say hello?',
          om: 'Akkamitti nagaa gaafachuu jaallatta?',
          ti: 'ብኸመይ ሰላም ክትብል ትፈቱ?',
        ),
        Tx(
          am: 'ማቀፍ ካልፈለግህ/ሽ ምን ማለት ትችላለህ/ሽ?',
          en: "What can you say if you don't want a hug?",
          om: 'Yoo hammatamuu hin barbaanne maal jechuu dandeessa?',
          ti: 'ሕቖፋ እንተዘይደሊኻ እንታይ ክትብል ትኽእል?',
        ),
        Tx(
          am: '"አይ" ስትል ማን ያዳምጥሃል/ሻል?',
          en: 'Who will listen when you say no?',
          om: 'Yeroo "lakki" jettu eenyutu si dhaggeeffata?',
          ti: '"ኣይፋል" ክትብል ከለኻ መን ይሰምዓካ?',
        ),
      ],
      beats: [
        NarrationBeat(
          Scene(
            Place.home,
            figures: [
              _auntie(Mood.happy),
              _liya(Mood.neutral, x: 0.55),
              _mama(Mood.happy, x: 0.82),
            ],
          ),
          const [
            Line(
              Tx(
                am: 'አክስት አልማዝ ልትጠይቅ መጣች። ለትልቅ እቅፍ እጆቿን ዘረጋች።',
                en: 'Auntie Almaz comes to visit. She opens her arms for a big hug.',
                om: 'Adaadaa Almaz nu daawwachuuf dhufte. Hammachiisa guddaaf harka ishee diriirsite.',
                ti: 'ሓትኖ ኣልማዝ ክትበጽሕ መጺኣ። ንዓቢ ሕቖፋ ኣእዳዋ ዘርጊሓ።',
              ),
            ),
            Line(
              speaker: 'auntie',
              Tx(
                am: 'ነዪ ሊያ! በደንብ እቀፊኝ!',
                en: 'Come here, Liya! Give me a big hug!',
                om: 'Kottu Liyaa! Cimsii na hammadhu!',
                ti: 'ንዒ ሊያ! ኣጽብቕኪ ሓቑፍኒ!',
              ),
            ),
            Line(
              speaker: 'liya',
              Tx(
                am: 'ዛሬ ማቀፍ አልፈልግም…',
                en: "I don't feel like a hug today…",
                om: 'Har\'a hammatamuu hin barbaadu…',
                ti: 'ሎሚ ሕቖፋ ኣይደልን…',
              ),
            ),
          ],
        ),
        NoticeBeat(
          scene: Scene(
            Place.home,
            figures: [
              _auntie(Mood.happy),
              _liya(Mood.worried, x: 0.55),
              _mama(Mood.neutral, x: 0.82),
            ],
          ),
          items: const [
            NoticeItem(
              speaker: 'auntie',
              isOff: true,
              text: Tx(
                am: 'አትፈሪ፣ እቀፊኝ!',
                en: "Don't be shy, hug me!",
                om: 'Hin qaana\'in, na hammadhu!',
                ti: 'ኣይትሕነኺ፣ ሓቑፍኒ!',
              ),
              why: Tx(
                am: 'ልጅ "አይ" ካለ በኋላ እንዲያቅፍ ማስገደድ ትክክል አይደለም፤ ቤተሰብም ቢሆን።',
                en: 'Pushing a child to hug after they said no is not okay, even in the family.',
                om: 'Mucaan erga "lakki" jedhee booda akka hammatu dirqisiisuun sirrii miti, maatii keessattillee.',
                ti: 'ቆልዓ "ኣይፋል" ምስ በለ ክሓቑፍ ምግዳድ ቅኑዕ ኣይኮነን፣ ኣብ ስድራ እውን።',
              ),
            ),
            NoticeItem(
              speaker: 'mama',
              isOff: false,
              text: Tx(
                am: 'ሊያ እንዴት ሰላም እንደምትል መምረጥ ትችላለች።',
                en: 'Liya can choose how to say hello.',
                om: 'Liyaan akkamitti nagaa akka gaafattu filachuu dandeessi.',
                ti: 'ሊያ ብኸመይ ሰላም ከም እትብል ክትመርጽ ትኽእል እያ።',
              ),
              why: Tx(
                am: 'ልጅ እንዲመርጥ መፍቀድ አክብሮት ነው።',
                en: 'Letting a child choose is respect.',
                om: 'Mucaan akka filatu heyyamuun kabaja dha.',
                ti: 'ቆልዓ ክመርጽ ምፍቃድ ኣኽብሮት እዩ።',
              ),
            ),
            NoticeItem(
              speaker: 'auntie',
              isOff: true,
              text: Tx(
                am: 'ካላቀፍሽኝ ታሳዝኚኛለሽ።',
                en: "You'll make me sad if you don't.",
                om: 'Yoo na hin hammatin na gaddisiifta.',
                ti: 'እንተዘይሓቖፍክኒ ተጕሂኒ ኢኺ።',
              ),
              why: Tx(
                am: 'እቅፍ ለማግኘት ሰውን ማሳዘን ጫና ነው።',
                en: 'Making someone feel bad to get a hug is pressure.',
                om: 'Hammachiisa argachuuf nama gaddisiisuun dhiibbaa dha.',
                ti: 'ሕቖፋ ንምርካብ ንሰብ ምጕሃይ ጸቕጢ እዩ።',
              ),
            ),
          ],
          feelings: const {Feeling.confused, Feeling.worried, Feeling.sad},
          feelingWhy: const Tx(
            am: 'ማቀፍ አለመፈለግ ምንም ችግር የለውም። ስሜታችን ዋጋ አለው።',
            en: "It's okay not to want a hug. Your feelings matter.",
            om: 'Hammatamuu dhiisuun rakkoo hin qabu. Miirri kee barbaachisaa dha.',
            ti: 'ሕቖፋ ዘይምድላይ ጸገም የብሉን። ስምዒትካ ኣገዳሲ እዩ።',
          ),
        ),
        const CareControlBeat(
          control: Tx(
            am: '"አይ" ካሉ በኋላ እንዲያቅፉ መገደድ።',
            en: 'Being made to hug someone after you said no.',
            om: 'Erga "lakki" jettee booda akka hammattu dirqamuu.',
            ti: '"ኣይፋል" ምስ በልካ ክትሓቑፍ ምግዳድ።',
          ),
          care: Tx(
            am: 'ሰላምታን በራስ መምረጥ፦ እጅ ማውለብለብ፣ እጅ ማጋጨት ወይም ፈገግታ።',
            en: 'Choosing your own hello: a wave, a high-five or a smile.',
            om: 'Nagaa gaafachuu kee ofii filachuu: harka raasuu, harka walitti rukutuu ykn seequu.',
            ti: 'ሰላምታኻ ባዕልኻ ምምራጽ፦ ኢድ ምውዝዋዝ፣ ኢድ ምጥቃዕ ወይ ፍሽኽታ።',
          ),
        ),
        // Every reply here is a safe one: there are many good ways to say no.
        ChoiceBeat(
          scene: Scene(
            Place.home,
            figures: [
              _auntie(Mood.happy),
              _liya(Mood.worried, x: 0.55),
              _mama(Mood.neutral, x: 0.82),
            ],
          ),
          prompt: const Tx(
            am: 'ሊያ ምን ማድረግ ትችላለች?',
            en: 'What could Liya do?',
            om: 'Liyaan maal gochuu dandeessi?',
            ti: 'ሊያ እንታይ ክትገብር ትኽእል?',
          ),
          options: const [
            ReplyOption(
              picture: ChoicePicture.wave,
              trust: 20,
              moods: {'liya': Mood.happy},
              text: Tx(
                am: 'በትህትና "አይ" ትበል',
                en: 'Say no kindly',
                om: 'Gaarummaan "lakki" jechuu',
                ti: 'ብትሕትና "ኣይፋል" ትበል',
              ),
              reaction: Line(
                speaker: 'liya',
                Tx(
                  am: 'አይ አመሰግናለሁ አክስቴ። እጄን ላውለብልብልሽ?',
                  en: 'No thank you, Auntie. Can I wave instead?',
                  om: 'Lakki galatoomi Adaadaa. Harka siif raasuu danda\'aa?',
                  ti: 'ኣይፋል የቐንየለይ ሓትኖ። ኢደይ ክውዝውዘልኪ?',
                ),
              ),
            ),
            ReplyOption(
              picture: ChoicePicture.highFive,
              trust: 20,
              moods: {'liya': Mood.happy, 'auntie': Mood.happy},
              text: Tx(
                am: 'በምትኩ እጅ ታጋጭ',
                en: 'High-five instead',
                om: 'Bakka isaa harka walitti rukutuu',
                ti: 'ኣብ ክንዲኡ ኢድ ምጥቃዕ',
              ),
              reaction: Line(
                speaker: 'auntie',
                Tx(
                  am: 'እጅ ማጋጨት? በጣም ደስ ይለኛል!',
                  en: 'A high-five? I love it!',
                  om: 'Harka walitti rukutuu? Baay\'een jaalladha!',
                  ti: 'ኢድ ምጥቃዕ? ኣዝዩ ደስ ይብለኒ!',
                ),
              ),
            ),
            ReplyOption(
              picture: ChoicePicture.stayClose,
              trust: 10,
              moods: {'liya': Mood.relieved},
              text: Tx(
                am: 'ከእማማ አጠገብ ትቆይ',
                en: 'Stay near Mama',
                om: 'Haadha bira turuu',
                ti: 'ኣብ ጥቓ ማማ ትጽናሕ',
              ),
              reaction: Line(
                speaker: 'mama',
                Tx(
                  am: 'ከእኔ ጋር መቆየት ትችያለሽ። አክስትሽ አሁንም ትወድሻለች።',
                  en: 'You can stay with me. Auntie still loves you.',
                  om: 'Na bira turuu dandeessa. Adaadaan kee amma iyyuu si jaallatti.',
                  ti: 'ምሳይ ክትጸንሒ ትኽእሊ ኢኺ። ሓትኖኺ ሕጂ እውን የፍቅረኪ እያ።',
                ),
              ),
            ),
          ],
        ),
        UnlockBeat(
          minTrust: 10, // every reply in this story is safe; all of them unlock
          scene: Scene(
            Place.home,
            figures: [
              _auntie(Mood.happy),
              _liya(Mood.happy, x: 0.55),
              _mama(Mood.happy, x: 0.82),
            ],
          ),
          lines: const [
            Line(
              speaker: 'mama',
              Tx(
                am: 'ሰውነትሽ የአንቺ ነው። ማን እንደሚያቅፍሽ አንቺ ትመርጫለሽ።',
                en: 'Your body belongs to you. You choose who hugs you.',
                om: 'Qaamni kee kan kee ti. Eenyu akka si hammatu ati filatta.',
                ti: 'ኣካላትኪ ናትኪ እዩ። መን ከም ዝሓቑፈኪ ንስኺ ትመርጺ።',
              ),
            ),
            Line(
              Tx(
                am: 'የሚያስቡልን ትልልቅ ሰዎች "አይ" ስንል ያዳምጡናል።',
                en: 'Grown-ups who care will listen when you say no.',
                om: 'Namoonni gurguddoon nuuf yaadan yeroo "lakki" jennu nu dhaggeeffatu.',
                ti: 'ዝሓልዩልና ዓበይቲ "ኣይፋል" ክንብል ከለና ይሰምዑና።',
              ),
            ),
          ],
        ),
      ],
    ),

    // --------------------------------------- Story 3: Tell a grown-up
    Chapter(
      image: LittleOnesArt.tell,
      // ⁠ (word joiner) stops the title breaking at "grown-|up".
      title: const Tx(am: 'ለትልቅ ሰው ንገሩ', en: 'Tell a grown-⁠up'),
      practice: const Tx(
        am: 'አይ በል፣ ራቅ፣ ንገር።',
        en: 'No, Go, Tell.',
        om: 'Lakki jedhi, Fagaadhu, Himi.',
        ti: 'ኣይፋል በል፣ ርሓቕ፣ ንገር።',
      ),
      discussion: const [
        Tx(
          am: 'የምታምናቸው ትልልቅ ሰዎች እነማን ናቸው? በጣቶችህ/ሽ እንቁጠራቸው።',
          en: "Who are your trusted grown-ups? Let's count them on your fingers.",
        ),
        Tx(
          am: 'ያዘነ ለሚመስል ጓደኛ ምን ልትለው ትችላለህ/ሽ?',
          en: 'What could you say to a friend who looks sad?',
        ),
        Tx(
          am: 'ትልቅ ሰው ካላዳመጠህ/ሽ ምን ማድረግ አለብህ/ሽ?',
          en: "What should you do if a grown-up doesn't listen?",
        ),
      ],
      beats: [
        NarrationBeat(
          Scene(Place.home, figures: [_liya(Mood.happy), _mama(Mood.happy)]),
          const [
            Line(
              Tx(
                am: 'ሁሉም ሰው የሚያምናቸው ትልልቅ ሰዎች አሉት፤ የሚያዳምጡና ደህንነትን የሚጠብቁ።',
                en: 'Everyone has trusted grown-ups: people who listen and help keep you safe.',
              ),
            ),
            Line(
              speaker: 'liya',
              Tx(
                am: 'የማምናቸው ትልልቅ ሰዎች እማማ፣ አያቴ እና መምህርቴ ናቸው።',
                en: 'My trusted grown-ups are Mama, Grandma and my teacher.',
              ),
            ),
          ],
        ),
        NarrationBeat(
          Scene(
            Place.school,
            figures: [_liya(Mood.neutral, x: 0.36), _abel(Mood.sad)],
          ),
          const [
            Line(
              Tx(
                am: 'በትምህርት ቤት የሊያ ጓደኛ አቤል ያዘነ ይመስላል።',
                en: "At school, Liya's friend Abel looks sad.",
              ),
            ),
            Line(
              speaker: 'abel',
              Tx(
                am: 'አንድ ሰው መጥፎ ሚስጥር ነገረኝ። ለመናገር ፈራሁ።',
                en: "Someone told me a bad secret. I'm scared to tell.",
              ),
            ),
          ],
        ),
        NoticeBeat(
          feeler: 'abel',
          scene: Scene(
            Place.school,
            figures: [_liya(Mood.worried, x: 0.36), _abel(Mood.sad)],
          ),
          items: const [
            NoticeItem(
              speaker: 'liya',
              isOff: false,
              text: Tx(am: 'ምሳዬን እንካፈል?', en: 'Want to share my lunch?'),
              why: Tx(
                am: 'መካፈልና ደግ መሆን የጓደኞች ስራ ነው።',
                en: 'Sharing and being kind are what friends do.',
              ),
            ),
            NoticeItem(
              speaker: 'abel',
              isOff: true,
              text: Tx(
                am: 'አንድ ሰው መጥፎ ሚስጥር ነገረኝ።',
                en: 'Someone told me a bad secret.',
              ),
              why: Tx(
                am: 'መጥፎ ሚስጥር ፍርሃት ወይም መጥፎ ስሜት ይሰጣል። መነገር አለበት።',
                en: 'A bad secret makes you feel scared or yucky. It should be told.',
              ),
            ),
            NoticeItem(
              speaker: 'abel',
              isOff: true,
              text: Tx(am: 'ለመናገር ፈራሁ።', en: "I'm scared to tell."),
              why: Tx(
                am: 'ለመናገር መፍራት ለሚታመን ትልቅ ሰው ለመንገር ምልክት ነው።',
                en: 'Feeling scared to tell is a sign to talk to a trusted grown-up.',
              ),
            ),
          ],
          feelings: const {Feeling.sad, Feeling.scared, Feeling.worried},
          feelingWhy: const Tx(
            am: 'ጓደኛ ሲፈራ ወይም ሲያዝን ደግነት ያስፈልገዋል እንጂ ማሾፍ አይደለም።',
            en: 'When a friend feels scared or sad, they need kindness, not teasing.',
          ),
        ),
        const CareControlBeat(
          control: Tx(
            am: 'መጥፎ ሚስጥርን ብቻ ይዞ መቆየት።',
            en: 'Keeping a bad secret all alone.',
          ),
          care: Tx(
            am: 'ለሚታመን ትልቅ ሰው መንገር፤ አንድ ሰው እስኪረዳ ድረስ ደጋግሞ መንገር።',
            en: 'Telling a trusted grown-up, and telling again until someone helps.',
          ),
        ),
        ChoiceBeat(
          scene: Scene(
            Place.school,
            figures: [_liya(Mood.neutral, x: 0.36), _abel(Mood.sad)],
          ),
          prompt: const Tx(
            am: 'ሊያ ለአቤል ምን ልትለው ትችላለች?',
            en: 'What can Liya say to Abel?',
          ),
          options: const [
            ReplyOption(
              picture: ChoicePicture.together,
              trust: 20,
              moods: {'abel': Mood.relieved, 'liya': Mood.happy},
              text: Tx(
                am: 'ጓደኛህ ነኝ። አብረን ለመምህርቷ እንንገር።',
                en: "I'm your friend. Let's tell Teacher together.",
              ),
              reaction: Line(
                speaker: 'abel',
                Tx(am: 'አብረን? እሺ።', en: 'Together? Okay.'),
              ),
            ),
            ReplyOption(
              picture: ChoicePicture.unkind,
              trust: -15,
              moods: {'abel': Mood.sad},
              text: Tx(
                am: 'ይህ ሞኝነት ነው። ማልቀስ አቁም።',
                en: "That's silly. Stop crying.",
              ),
              reaction: Line(
                speaker: 'abel',
                Tx(am: 'እንግዲያው ለማንም አልነግርም።', en: "Then I won't tell anyone."),
              ),
            ),
            ReplyOption(
              picture: ChoicePicture.hush,
              trust: -15,
              moods: {'abel': Mood.scared},
              text: Tx(
                am: 'አትንገር፤ ትቀጣለህ።',
                en: "Don't tell, or you'll get in trouble.",
              ),
              reaction: Line(
                speaker: 'abel',
                Tx(am: 'እቀጣለሁ እንዴ?', en: 'Will I get in trouble?'),
              ),
            ),
          ],
        ),
        UnlockBeat(
          minTrust: 20,
          scene: Scene(
            Place.school,
            figures: [
              _liya(Mood.happy, x: 0.3),
              _abel(Mood.relieved, x: 0.52),
              _teacher(Mood.happy),
            ],
          ),
          lines: const [
            Line(
              speaker: 'teacher',
              Tx(
                am: 'ስለነገርከኝ አመሰግናለሁ አቤል። ደህና ነህ፤ እረዳሃለሁ።',
                en: 'Thank you for telling me, Abel. You are safe, and I will help.',
              ),
            ),
            Line(
              Tx(
                am: 'የሆነ ነገር ትክክል ካልመሰለ፦ "አይ" በል፣ ራቅ፣ ለምታምነው ትልቅ ሰው ንገር።',
                en: 'If something feels wrong: say no, get away, and tell a grown-up you trust.',
              ),
            ),
            Line(
              Tx(
                am: 'የመጀመሪያው ትልቅ ሰው ካላዳመጠ፣ አንድ ሰው እስኪያዳምጥ ድረስ መንገርህን ቀጥል።',
                en: "If the first grown-up doesn't listen, keep telling until someone does.",
              ),
            ),
          ],
        ),
      ],
    ),

    // ------------------------------------- Story 4: Everyone can play
    Chapter(
      image: LittleOnesArt.play,
      title: const Tx(am: 'ሁሉም መጫወት ይችላል', en: 'Everyone can play'),
      practice: const Tx(am: 'ሁሉም መጫወት ይችላል!', en: 'Everyone can play!'),
      discussion: const [
        Tx(
          am: 'አንድ ሰው አግልሎህ/ሽ ያውቃል? ምን ተሰማህ/ሽ?',
          en: 'Has anyone ever left you out? How did it feel?',
        ),
        Tx(
          am: 'ሴቶችና ወንዶች ልጆች አብረው የትኞቹን ጨዋታዎች መጫወት ይችላሉ?',
          en: 'What games can girls and boys play together?',
        ),
        Tx(
          am: 'አንድ ሰው ሲገለል ካየህ/ሽ ምን ማድረግ ትችላለህ/ሽ?',
          en: 'What can you do if you see someone left out?',
        ),
      ],
      beats: [
        NarrationBeat(
          Scene(
            Place.park,
            figures: [
              _kid(Mood.neutral),
              _liya(Mood.happy),
              _yonas(Mood.neutral),
            ],
          ),
          const [
            Line(
              Tx(
                am: 'በእረፍት ሰዓት ወንዶቹ ልጆች እግር ኳስ እየተጫወቱ ነው።',
                en: 'At break time, the boys are playing football.',
              ),
            ),
            Line(
              speaker: 'liya',
              Tx(am: 'እኔም መጫወት እችላለሁ?', en: 'Can I play too?'),
            ),
            Line(
              speaker: 'yonas',
              Tx(
                am: 'አይ! እግር ኳስ ለወንዶች ብቻ ነው።',
                en: 'No! Football is only for boys.',
              ),
            ),
          ],
        ),
        NoticeBeat(
          scene: Scene(
            Place.park,
            figures: [
              _kid(Mood.neutral),
              _liya(Mood.sad),
              _yonas(Mood.neutral),
            ],
          ),
          items: const [
            NoticeItem(
              speaker: 'yonas',
              isOff: true,
              text: Tx(
                am: 'እግር ኳስ ለወንዶች ብቻ ነው።',
                en: 'Football is only for boys.',
              ),
              why: Tx(
                am: 'ጨዋታ ለሁሉም ነው። ሴት ስለሆነች ብቻ ማግለል ፍትሐዊ አይደለም።',
                en: 'Games are for everyone. Leaving someone out because she is a girl is unfair.',
              ),
            ),
            NoticeItem(
              speaker: 'kid',
              isOff: false,
              text: Tx(am: 'ሊያ በጣም ፈጣን ናት!', en: 'Liya is really fast!'),
              why: Tx(
                am: 'የሌላውን ችሎታ ማየት ደግነት ነው።',
                en: 'Noticing what someone is good at is kind.',
              ),
            ),
            NoticeItem(
              speaker: 'yonas',
              isOff: true,
              text: Tx(am: 'ሂጂ ከዚህ።', en: 'Go away.'),
              why: Tx(
                am: 'ሰውን ማባረር ስሜቱን ይጎዳል።',
                en: 'Pushing someone away hurts their feelings.',
              ),
            ),
          ],
          feelings: const {Feeling.sad, Feeling.confused, Feeling.worried},
          feelingWhy: const Tx(
            am: 'መገለል ሀዘንና ብቸኝነት ሊያስከትል ይችላል።',
            en: 'Being left out can make us feel sad and lonely.',
          ),
        ),
        const CareControlBeat(
          control: Tx(
            am: 'ማንነቱን ምክንያት አድርጎ ሰውን ማግለል።',
            en: 'Leaving someone out because of who they are.',
          ),
          care: Tx(
            am: 'ሁሉም መጫወት ይችላል፤ ተራ በተራ መጫወትና ኳስ ማቀበል።',
            en: 'Everyone can play: taking turns and passing the ball.',
          ),
        ),
        ChoiceBeat(
          scene: Scene(
            Place.park,
            figures: [
              _kid(Mood.neutral),
              _liya(Mood.sad),
              _yonas(Mood.neutral),
            ],
          ),
          prompt: const Tx(
            am: 'ለዮናስ ምን ማለት ይቻላል?',
            en: 'What could you say to Yonas?',
          ),
          options: const [
            ReplyOption(
              picture: ChoicePicture.leaveOut,
              trust: -10,
              moods: {'yonas': Mood.angry, 'liya': Mood.sad},
              text: Tx(
                am: 'እንግዲያው እኛም ከአንተ ጋር አንጫወትም!',
                en: "Then we won't play with you either!",
              ),
              reaction: Line(
                speaker: 'yonas',
                Tx(am: 'እሺ፣ ማንም አይጫወትም!', en: 'Fine, nobody plays!'),
              ),
            ),
            ReplyOption(
              picture: ChoicePicture.include,
              trust: 20,
              moods: {'liya': Mood.happy, 'yonas': Mood.happy},
              text: Tx(
                am: 'ሁሉም መጫወት ይችላል። አብረን ቡድን እንሥራ!',
                en: "Everyone can play. Let's make teams together!",
              ),
              reaction: Line(
                speaker: 'yonas',
                Tx(
                  am: 'እሺ… ሊያ፣ የእኔ ቡድን ውስጥ ነሽ!',
                  en: "Okay… Liya, you're on my team!",
                ),
              ),
            ),
            ReplyOption(
              picture: ChoicePicture.watch,
              trust: -10,
              moods: {'liya': Mood.sad},
              text: Tx(
                am: 'ተዪው ሊያ። ዝም ብለሽ ተመልከቺ።',
                en: 'Never mind, Liya. Just watch.',
              ),
              reaction: Line(
                speaker: 'liya',
                Tx(am: 'ግን እኔም መጫወት እፈልጋለሁ…', en: 'But I want to play too…'),
              ),
            ),
          ],
        ),
        UnlockBeat(
          minTrust: 20,
          scene: Scene(
            Place.park,
            figures: [
              _kid(Mood.happy),
              _liya(Mood.happy, holding: Prop.ball),
              _yonas(Mood.happy),
            ],
          ),
          lines: const [
            Line(
              Tx(
                am: 'ሊያ ጎል አገባች! ሁሉም አጨበጨቡ።',
                en: 'Liya scores a goal! Everyone cheers.',
              ),
            ),
            Line(
              speaker: 'yonas',
              Tx(
                am: 'ጎበዝ ነሽ! ነገም አብረሽን ትጫወቻለሽ?',
                en: "You're good! Will you play with us tomorrow?",
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// The first draft of story 2 ("Surprise or secret?", Liya and a
/// shopkeeper). Replaced on the shelf by the team's Meron story; kept so
/// it can come back.
final retiredSurpriseOrSecret = Chapter(
  image: LittleOnesArt.secret,
  translated: const {Lang.om, Lang.ti},
  title: const Tx(
    am: 'ድንገተኛ ወይስ ሚስጥር?',
    en: 'Surprise or secret?',
    om: 'Kennaa tasaa moo iccitii?',
    ti: 'ሃንደበት ድዩ ምስጢር?',
  ),
  practice: const Tx(
    am: 'ድንገተኛ ስጦታ ያስደስታል። መጥፎ ሚስጥር መነገር አለበት።',
    en: 'Surprises are happy. Bad secrets should be told.',
    om: 'Kennaan tasaa ni gammachiisa. Iccitiin hamaan himamuu qaba.',
    ti: 'ሃንደበት የሐጕስ። ሕማቕ ምስጢር ክንገር ኣለዎ።',
  ),
  discussion: const [
    Tx(
      am: 'በድንገተኛ ስጦታ እና በሚስጥር መካከል ያለው ልዩነት ምንድን ነው?',
      en: 'What is the difference between a surprise and a secret?',
      om: 'Garaagarummaan kennaa tasaa fi iccitii maali?',
      ti: 'ኣብ መንጎ ሃንደበትን ምስጢርን ዘሎ ፍልልይ እንታይ እዩ?',
    ),
    Tx(
      am: 'አንድ ሰው መጥፎ ስሜት የሚሰጥ ሚስጥር ቢነግርህ/ሽ፣ ለማን ትናገራለህ/ሽ?',
      en: 'Who would you tell if someone asked you to keep a secret that felt yucky?',
      om: 'Namni tokko iccitii miira hamaa siif kennu akka qabattu yoo si gaafate, eenyutti himta?',
      ti: 'ሓደ ሰብ ሕማቕ ስምዒት ዝህብ ምስጢር ክትሕዝ እንተሓቲቱካ፣ ንመን ምነገርካ?',
    ),
    Tx(
      am: 'የሆነ ነገር ትክክል ሳይሆን ሲቀር ሰውነትህ/ሽ ምን ይሰማዋል?',
      en: 'How does your body feel when something is not okay?',
      om: 'Wanti tokko sirrii yoo hin taane, qaamni kee maal sitti dhaga\'ama?',
      ti: 'ሓደ ነገር ጽቡቕ ምስ ዘይኸውን ኣካላትካ እንታይ ይስምዖ?',
    ),
  ],
  beats: [
    NarrationBeat(
      Scene(
        Place.home,
        figures: [_liya(Mood.happy, x: 0.5, holding: Prop.gift)],
      ),
      const [
        Line(
          Tx(
            am: 'ሊያ ለእማማ የልደት ቀን ድንገተኛ ስጦታ እያዘጋጀች ነው።',
            en: "Liya is making a surprise for Mama's birthday.",
            om: 'Liyaan guyyaa dhalootaa haadha isheetiif kennaa tasaa qopheessaa jirti.',
            ti: 'ሊያ ንልደት ማማ ሃንደበታዊ ህያብ ተዳሉ ኣላ።',
          ),
        ),
        Line(
          speaker: 'liya',
          Tx(
            am: 'ሽሽ! ድንገተኛ ነው። እማማ በልደቷ ቀን ታየዋለች!',
            en: "Shh! It's a surprise. Mama will see it on her birthday!",
            om: 'Ssh! Kennaa tasaa dha. Haati koo guyyaa dhaloota ishee ni argiti!',
            ti: 'ሽሽ! ሃንደበት እዩ። ማማ ኣብ ልደታ ክትርእዮ እያ!',
          ),
        ),
      ],
    ),
    NarrationBeat(
      Scene(
        Place.street,
        figures: [
          _liya(Mood.confused, holding: Prop.candy),
          _shopkeeper(Mood.neutral),
        ],
      ),
      const [
        Line(
          Tx(
            am: 'በሱቁ ውስጥ ባለ ሱቁ ለሊያ ከረሜላ ሰጣት።',
            en: 'At the shop, the shopkeeper gives Liya some sweets.',
            om: 'Suuqii keessatti, abbaan suuqii Liyaaf mi\'aawaa kenne.',
            ti: 'ኣብ ድኳን፣ ዋና ድኳን ንሊያ ከረሜላ ሃባ።',
          ),
        ),
        Line(
          speaker: 'shopkeeper',
          Tx(
            am: 'ይህ የእኛ ትንሽ ሚስጥር ነው። ለእማማሽ እንዳትነግሪ።',
            en: "This is our little secret. Don't tell your mama.",
            om: 'Kun iccitii keenya xiqqoo dha. Haadha keetti hin himin.',
            ti: 'እዚ ናትና ንእሽቶ ምስጢር እዩ። ንማማኺ ከይትነግርያ።',
          ),
        ),
      ],
    ),
    NoticeBeat(
      scene: Scene(
        Place.street,
        figures: [
          _liya(Mood.confused, holding: Prop.candy),
          _shopkeeper(Mood.neutral),
        ],
      ),
      items: const [
        NoticeItem(
          speaker: 'shopkeeper',
          isOff: true,
          text: Tx(
            am: 'ይህ የእኛ ትንሽ ሚስጥር ነው።',
            en: 'This is our little secret.',
            om: 'Kun iccitii keenya xiqqoo dha.',
            ti: 'እዚ ናትና ንእሽቶ ምስጢር እዩ።',
          ),
          why: Tx(
            am: 'ትልቅ ሰው ልጅን ከቤተሰቡ ሚስጥር እንዲደብቅ መጠየቅ የለበትም።',
            en: 'A grown-up should never ask a child to keep secrets from their family.',
            om: 'Namni guddaan mucaa iccitii maatii isaa irraa akka dhoksu gaafachuu hin qabu.',
            ti: 'ዓቢ ሰብ ንቆልዓ ካብ ስድራኡ ምስጢር ክሓብእ ክሓቶ የብሉን።',
          ),
        ),
        NoticeItem(
          speaker: 'liya',
          isOff: false,
          text: Tx(
            am: 'ለእማማ ልደት ድንገተኛ ስጦታ ነው!',
            en: "It's a surprise for Mama's birthday!",
            om: 'Guyyaa dhaloota haadhaatiif kennaa tasaa dha!',
            ti: 'ንልደት ማማ ሃንደበት እዩ!',
          ),
          why: Tx(
            am: 'ድንገተኛ ስጦታ ደስ የሚል ነው፤ ሁሉም በቅርቡ ያውቁታል።',
            en: 'A surprise is happy, and everyone finds out soon.',
            om: 'Kennaan tasaa gammachiisaa dha; hundi dhiyootti ni beeku.',
            ti: 'ሃንደበት ዘሐጕስ እዩ፤ ኩሉ ሰብ ቀልጢፉ ይፈልጦ።',
          ),
        ),
        NoticeItem(
          speaker: 'shopkeeper',
          isOff: true,
          text: Tx(
            am: 'ለእማማሽ እንዳትነግሪ።',
            en: "Don't tell your mama.",
            om: 'Haadha keetti hin himin.',
            ti: 'ንማማኺ ከይትነግርያ።',
          ),
          why: Tx(
            am: 'ደህና የሆኑ ትልልቅ ሰዎች ለቤተሰብ ሁሉንም ነገር መንገርን ይደግፋሉ።',
            en: 'Safe grown-ups are happy for you to tell your family anything.',
            om: 'Namoonni gurguddoon nagaa ta\'an waan hunda maatiitti himuu ni deeggaru.',
            ti: 'ውሑሳት ዓበይቲ ንስድራ ኩሉ ነገር ምንጋር ይድግፉ።',
          ),
        ),
      ],
      feelings: const {Feeling.confused, Feeling.worried, Feeling.scared},
      feelingWhy: const Tx(
        am: 'በሆድ ውስጥ የሚሰማ እንግዳ ስሜት ሰውነታችን "ለምናምነው ትልቅ ሰው ንገር" የሚልበት መንገድ ነው።',
        en: 'A funny feeling in your tummy is your body saying: tell a grown-up you trust.',
        om: 'Miirri garaa keessatti dhaga\'amu, qaamni kee "nama guddaa amantutti himi" jedhaa jira.',
        ti: 'ኣብ ከብዲ ዝስማዕ ፍሉይ ስምዒት፣ ኣካላትካ "ነቲ እትኣምኖ ዓቢ ሰብ ንገሮ" ይብለካ ኣሎ።',
      ),
    ),
    const CareControlBeat(
      control: Tx(
        am: 'ለዘላለም እንዲደበቅ የሚፈለግ፣ መጥፎ ስሜት የሚሰጥ ሚስጥር።',
        en: 'A secret you must keep forever, that gives you a yucky feeling.',
        om: 'Iccitii bara baraan dhoksuu qabdu, miira hamaa siif kennu.',
        ti: 'ንዘልኣለም ክሕባእ ዝድለ፣ ሕማቕ ስምዒት ዝህብ ምስጢር።',
      ),
      care: Tx(
        am: 'ድንገተኛ ስጦታ ደስ የሚል ነው፤ ሁሉም በቅርቡ ያውቁታል፤ ልክ እንደ ልደት ስጦታ።',
        en: 'A surprise is happy, and everyone finds out soon, like a birthday gift.',
        om: 'Kennaan tasaa gammachiisaa dha, hundi dhiyootti ni beeku, akkuma kennaa guyyaa dhalootaa.',
        ti: 'ሃንደበት ዘሐጕስ እዩ፣ ኩሉ ሰብ ቀልጢፉ ይፈልጦ፣ ከም ህያብ ልደት።',
      ),
    ),
    ChoiceBeat(
      scene: Scene(
        Place.home,
        figures: [
          _liya(Mood.worried, holding: Prop.candy),
          _mama(Mood.neutral),
        ],
      ),
      prompt: const Tx(
        am: 'ሊያ ምን ማድረግ አለባት?',
        en: 'What should Liya do?',
        om: 'Liyaan maal gochuu qabdi?',
        ti: 'ሊያ እንታይ ክትገብር ኣለዋ?',
      ),
      options: const [
        ReplyOption(
          picture: ChoicePicture.hush,
          trust: -10,
          moods: {'liya': Mood.worried},
          text: Tx(
            am: 'ሚስጥሩን ይዛ ዝም ትበል።',
            en: 'Keep the secret and say nothing.',
            om: 'Iccitii qabattee callisuu.',
            ti: 'ነቲ ምስጢር ሒዛ ስቕ ትበል።',
          ),
          reaction: Line(
            speaker: 'liya',
            Tx(
              am: 'ሆዴ እንግዳ ስሜት እየተሰማው ነው…',
              en: 'My tummy feels funny…',
              om: 'Garaan koo akka malee natti dhaga\'ama…',
              ti: 'ከብደይ ፍሉይ ስምዒት ይስምዖ ኣሎ…',
            ),
          ),
        ),
        ReplyOption(
          picture: ChoicePicture.tell,
          trust: 20,
          moods: {'liya': Mood.happy, 'mama': Mood.happy},
          text: Tx(
            am: 'ለእማማ ትንገር፦ "ባለ ሱቁ ሚስጥር እንድይዝ ነገረኝ።"',
            en: 'Tell Mama: "The shopkeeper told me to keep a secret."',
            om: 'Haadhaatti himuu: "Abbaan suuqii iccitii akkan qabadhu natti hime."',
            ti: 'ንማማ ትንገራ፦ "ዋና ድኳን ምስጢር ክሕዝ ነጊሩኒ።"',
          ),
          reaction: Line(
            speaker: 'mama',
            Tx(
              am: 'ስለነገርሽኝ አመሰግናለሁ። ትክክለኛውን ነገር አድርገሻል።',
              en: 'Thank you for telling me. You did the right thing.',
              om: 'Waan natti himteef galatoomi. Waan sirrii goote.',
              ti: 'ስለ ዝነገርክኒ የቐንየለይ። ቅኑዕ ነገር ገይርኪ።',
            ),
          ),
        ),
        ReplyOption(
          picture: ChoicePicture.sweets,
          trust: -10,
          moods: {'liya': Mood.confused},
          text: Tx(
            am: 'ከባለ ሱቁ ተጨማሪ ከረሜላ ትጠይቅ።',
            en: 'Ask the shopkeeper for more sweets.',
            om: 'Abbaa suuqii mi\'aawaa dabalataa gaafachuu.',
            ti: 'ካብ ዋና ድኳን ተወሳኺ ከረሜላ ትሕተት።',
          ),
          reaction: Line(
            Tx(
              am: 'ከረሜላ መጥፎ ሚስጥርን ጥሩ ሊያደርግ አይችልም።',
              en: "Sweets can't make a yucky secret okay.",
              om: 'Mi\'aawaan iccitii hamaa gaarii gochuu hin danda\'u.',
              ti: 'ከረሜላ ንሕማቕ ምስጢር ጽቡቕ ክገብሮ ኣይክእልን።',
            ),
          ),
        ),
      ],
    ),
    UnlockBeat(
      minTrust: 15,
      scene: Scene(
        Place.home,
        figures: [_liya(Mood.happy, x: 0.46), _mama(Mood.happy, x: 0.62)],
      ),
      lines: const [
        Line(
          speaker: 'mama',
          Tx(
            am: 'ማንም ሚስጥር ነው ቢልሽም ሁልጊዜ ልትነግሪኝ ትችያለሽ። በመንገርሽ በፍጹም አትቀጪም።',
            en: 'You can always tell me, even if someone says it is a secret. You will never be in trouble for telling.',
            om: 'Namni tokko iccitii dha jedhus, yeroo hunda natti himuu dandeessa. Waan himteef gonkumaa rakkoo hin argattu.',
            ti: 'ሓደ ሰብ ምስጢር እዩ እንተበለኪ እውን፣ ኩሉ ግዜ ክትነግርኒ ትኽእሊ ኢኺ። ብምንጋርኪ ፈጺምኪ ኣይትቕጽዕን ኢኺ።',
          ),
        ),
      ],
    ),
  ],
);
