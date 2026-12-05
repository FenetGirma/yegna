import 'dart:ui';

import 'models.dart';

// Selam's story (Adult): "ፍቅር ወይስ ክትትል?" (Love or surveillance?).
//
// Amharic is the team's text. English is a translation for the English
// version and for the line shown under the Amharic. Tigrinya is the team's
// translation; where they wrote a message and the line around it as one
// sentence, it is split to match the bubbles. The Tigrinya shelf texts
// (blurb, intro, note), captions, choice labels, the thought bubble and the
// content note were drafted by us and need a native speaker's review. Afaan
// Oromoo falls back to Amharic until translated.
//
// The reader plays Selam ("If you were Selam, what would you say?"), so her
// own messages show as sent, on the right of the phone chat.

const _home = Scene(Place.home);
const _wedding = Scene(Place.yard);
const _night = Scene(Place.night);

const _dawit = 'dawit';

final selamStory = Story(
  id: 'selam',
  kind: StoryKind.youngWomen,
  protagonist: 'selam',
  // Recordings: am/ is the team's; en/ was made with ElevenLabs (Sarah
  // narrates, Jessica is Selam, Eric is Dawit).
  voiceFolder: 'assets/audio/selam',
  voiced: const {Lang.am, Lang.en},
  // Shelf card: Selam at her desk.
  coverImage: 'assets/images/selam_studying.jpg',
  shelf: const ShelfInfo(
    // Selam's face, centred near the top of the card.
    coverZoom: 1.2,
    coverFocus: Offset(0, -0.6),
    minutes: 6,
    startImage: 'assets/images/selam_phone.jpg',
    eyebrow: Tx(
      am: 'የፍቅር ግንኙነት · ቴሌግራም',
      en: 'Dating · Telegram',
      om: 'Jaalala · Telegram',
      ti: 'ፍቕሪ · ቴሌግራም',
    ),
    title: Tx(
      am: 'ፍቅር ወይስ ክትትል?',
      en: 'Love or surveillance?',
      om: 'Jaalala moo hordoffii?',
      ti: 'ፍቕሪ ወይስ ቍጽጽር?',
    ),
    blurb: Tx(
      am: 'ዳዊት በየሰዓቱ ይጽፍላታል። ፍቅር ነው ወይስ ክትትል?',
      en: 'Dawit writes to her every hour. Is it love, or is he watching her?',
      ti: 'ዳዊት ኣብ ነፍሲ ወከፍ ሰዓት ይጽሕፈላ። ፍቕሪ ድዩ ወይስ ይከታተላ ኣሎ?',
    ),
    role: Tx(am: 'አንቺ ሰላም ነሽ።', en: 'You are Selam.', ti: 'ንስኺ ሰላም ኢኺ።'),
    intro: Tx(
      am: 'ሰላም ለዩኒቨርሲቲ መግቢያ ፈተና እየተዘጋጀች ነው። ዳዊት ደግሞ ልዩ እንደሆነች ያስብላታል። እያንዳንዱን ምልክት በጥንቃቄ ተመልከቺ፤ አንቺ ብትሆኚ ምን እንደምታደርጊ ወስኚ።',
      en: 'Selam is preparing for her university entrance exam, and Dawit makes her feel special. Watch each sign closely and decide what you would do.',
      ti: 'ሰላም ንመእተዊ ፈተና ዩኒቨርስቲ ትዳሎ ኣላ፤ ዳዊት ድማ ፍልይቲ ከም ዝኾነት የስምዓላ። ነፍሲ ወከፍ ምልክት ብጥንቃቐ ተዓዘቢ፤ ንስኺ እንተትኾኒ እንታይ ምገበርኪ ወስኒ።',
    ),
    note: Tx(
      am: 'ይህ ታሪክ በፍቅር ግንኙነት ውስጥ ስላለ ክትትልና ቁጥጥር ነው። ጥቃት አይታይም። በማንኛውም ጊዜ መውጣት ትችያለሽ።',
      en: 'This story is about monitoring and control in a relationship. No violence is shown. You can leave at any time.',
      ti: 'እዚ ዛንታ ብዛዕባ ኣብ ፍቕራዊ ርክብ ዘሎ ምክትታልን ቁጽጽርን እዩ። ዓመጽ ኣይርኣን። ኣብ ዝኾነ ግዜ ክትወጽኢ ትኽእሊ ኢኺ።',
    ),
  ),
  // One fixed avatar colour per character, from the app palette.
  cast: const [
    CastMember(
      'selam',
      Tx(am: 'ሰላም', en: 'Selam', om: 'Salaam', ti: 'ሰላም'),
      Color(0xFF4A2340),
      tint: Color(0xFFF3E9EF),
    ),
    CastMember(
      'dawit',
      Tx(am: 'ዳዊት', en: 'Dawit', om: 'Daawit', ti: 'ዳዊት'),
      Color(0xFF7A5A3A),
      tint: Color(0xFFE8DCC8),
    ),
    CastMember(
      'almaz',
      Tx(am: 'አልማዝ', en: 'Almaz', om: 'Almaaz', ti: 'ኣልማዝ'),
      Color(0xFF1F6B47),
      tint: Color(0xFFEAF6EF),
    ),
  ],
  wordsToKeep: const [
    Tx(
      am: 'የሚያከብርሽ ሰው ውሳኔሽን ያከብራል።',
      en: 'Someone who respects you respects your decisions.',
      om: 'Namni si kabaju murtoo kee ni kabaja.',
      ti: 'ዘኽብረኪ ሰብ ውሳኔኺ የኽብር።',
    ),
    Tx(
      am: 'ጊዜሽ፣ ትኩረትሽና ነጻነትሽ የራስሽ ናቸው።',
      en: 'Your time, your focus and your freedom are yours.',
      om: 'Yeroon kee, xiyyeeffannaan kee fi bilisummaan kee kan kee ti.',
      ti: 'ግዜኺ፣ ኣቓልቦኺን ናጽነትኪን ናትኪ እዮም።',
    ),
    Tx(
      am: 'ስጦታ ወይም ገንዘብ ውሳኔሽን አይገዛም።',
      en: "Gifts or money can't buy your decisions.",
      om: 'Kennaan ykn maallaqni murtoo kee hin bitu.',
      ti: 'ህያብ ወይ ገንዘብ ውሳኔኺ ኣይዕድግን።',
    ),
  ],
  chapters: [
    Chapter(
      title: const Tx(
        am: 'ፍቅር ወይስ ክትትል?',
        en: 'Love or surveillance?',
        ti: 'ፍቕሪ ወይስ ቍጽጽር?',
      ),
      // Tigrinya: the team's translation.
      translated: const {Lang.ti},
      contentNote: const Tx(
        am: 'ይህ ታሪክ ገና ሳይተዋወቁ የሚሰጥ ከልክ ያለፈ ፍቅርንና በስልክ የሚደረግ ክትትልን ያሳያል።',
        en: 'This story shows too much attention too soon, and a partner watching when you are online.',
        ti: 'እዚ ዛንታ ገና ከይተፋለጡ ዝወሃብ ካብ ዓቐን ዝሓለፈ ፍቕርን ብተሌፎን ዝግበር ምክትታልን የርኢ።',
      ),
      beats: const [
        // ------------------------------------------------ Debre Birhan
        NarrationBeat(
          _home,
          caption: Tx(am: 'ደብረ ብርሃን', en: 'Debre Birhan', ti: 'ደብረ ብርሃን'),
          image: 'assets/images/selam_studying.jpg',
          [
            Line(
              audio: '01_background',
              Tx(
                am: 'ሰላም የአሥራ ዘጠኝ ዓመት ሴት ናት። ደብረ ብርሃን ውስጥ ከአክስቷ አልማዝ ጋር እየኖረች ለዩኒቨርሲቲ መግቢያ ፈተና ጠንክራ እየተዘጋጀች ነው።',
                en: 'Selam is 19. She lives with her aunt Almaz in Debre Birhan and is studying hard for the university entrance exam.',
                ti: 'ሰላም ዕድሚኣ ዓሰርተው ትሽዓተ ዓመት ዝኾነ ጓል እያ። ኣብ ደብረ ብርሃን ምስ ሓትነኣ ኣልማዝ እናነበረት፡ ንመእተዊ ፈተና ዩኒቨርስቲ ብትግሃት ትዳሎ ኣላ።',
              ),
            ),
          ],
        ),
        // ------------------------------------------------- The wedding
        NarrationBeat(
          _wedding,
          caption: Tx(
            am: 'የአጎቷ ልጅ ሠርግ',
            en: "Her cousin's wedding",
            ti: 'መርዓ ወዲ ሓወቦኣ',
          ),
          image: 'assets/images/selam_wedding.jpg',
          [
            Line(
              audio: '02_wedding',
              Tx(
                am: 'የአጎቷ ልጅ ሠርግ ላይ ዳዊትን ተዋወቀችው። ዳዊት የሠላሳ አንድ ዓመት ወጣት ሲሆን፣ አዲስ አበባ ውስጥ ትንሽ የንግድ ስራ አለው።',
                en: "At her cousin's wedding, she meets Dawit. He is 31 and runs a small business in Addis Ababa.",
                ti: 'ኣብ መርዓ ወዲ ሓወቦኣ ምስ ዳዊት ተላለየት። ዳዊት ዕድሚኡ ሰላሳን ሓደን ዝኾነ መንእሰይ ኮይኑ፡ ኣብ ኣዲስ ኣበባ ንእሽቶ ንግዲ ኣለዎ።',
              ),
            ),
            Line(
              audio: '03_he_likes_her',
              Tx(
                am: 'ሰላምን እንደወደዳት ከፊቱ በግልጽ ይታያል።',
                en: "It's written all over his face: he likes Selam.",
                ti: 'ንሰላም ኣብ ዝረኣየላ ግዜ ኩሉ ፍሽኽታኡ ኣይቋረጽን።',
              ),
            ),
          ],
        ),
        // ---------------------------------------------- The next week
        NarrationBeat(
          _home,
          caption: Tx(
            am: 'በሚቀጥለው ሳምንት',
            en: 'The next week',
            ti: 'ኣብ ዝቕጽል ሰሙን',
          ),
          image: 'assets/images/selam_phone.jpg',
          [
            Line(
              audio: '04_next_week',
              Tx(
                am: 'በሚቀጥለው ሳምንት ዳዊት በየሰዓቱ በቴሌግራም መልእክት ይልክላታል። ካርድ ይሞላላታል፤ "ለቡናሽ" እያለ በቴሌብር ገንዘብ ይልክላታል።',
                en: 'The next week, Dawit messages her on Telegram every hour. He tops up her phone and sends her money on telebirr, "for your coffee".',
                ti: 'ኣብ ዝቕጽል ሰሙን ዳዊት ኣብ ነፍሲ ወከፍ ሰዓት ብቴሌግራም መልእኽቲ ይሰደላ። ካርድ ይመልኣላ፤ "ንቡንኪ" እናበለ ብቴሌብር ገንዘብ ይሰደላ።',
              ),
            ),
            Line(
              audio: '05_dawit_never_met',
              speaker: _dawit,
              message: true,
              Tx(
                am: 'እንዳንቺ አይነት ሰው አጊንቼ አላውቅም።',
                en: "I've never met anyone like you.",
                ti: 'ከማኺ ዝበለት ሰብ ረኺበ ኣይፈልጥን።',
              ),
            ),
            Line(
              audio: '06_dawit_not_like_others',
              speaker: _dawit,
              message: true,
              Tx(
                am: 'አንቺ እንደሌሎች ሴቶች አይደለሽም።',
                en: "You're not like other girls.",
                ti: 'ንስኺ ከም ካልኦት ኣዋልድ ኣይኮንክን።',
              ),
            ),
            Line(
              audio: '07_feels_special',
              Tx(
                am: 'ሰላም እንደዚህ ልዩ የሆነች መስሎ ተሰምቷት አያውቅም።',
                en: 'Selam has never felt so special.',
                ti: 'ሰላም ከምዚ ፍልይቲ ኮይና ተሰሚዓ ኣይትፈልጥን።',
              ),
            ),
          ],
        ),
        // -------------------------------------------------------- 10 PM
        NarrationBeat(
          _night,
          caption: Tx(
            am: 'ከምሽቱ 4 ሰዓት · 10 PM',
            en: '10 PM',
            ti: 'ሰዓት 4 ናይ ምሸት · 10 PM',
          ),
          image: 'assets/images/selam_night.jpg',
          [
            Line(
              audio: '08_night',
              Tx(
                am: 'አንድ ቀን ከምሽቱ 1 ሰዓት ላይ እያነበበች ስለነበር ለጻፈላት መልእክት መልስ አልሰጠችም። አራት ሰዓት ላይ ሌላ መልእክት ገባላት፦',
                en: "One evening at 7, Selam is reading, so she doesn't answer his message. At 10, another message arrives:",
                ti: 'ሓደ መዓልቲ ምሸት ተጽንዕ ስለ ዝነበረት ንዝጸሓፈላ መልእኽቲ መልሲ ኣይሃበትን። ሰዓት ኣርባዕተ ናይ ምሸት ካልእ መልእኽቲ መጸ፦',
              ),
            ),
            Line(
              audio: '09_dawit_why',
              speaker: _dawit,
              message: true,
              time: '22:00',
              Tx(
                am: 'ምንድነው ሚዘጋሽ? ኦንላይን እንደነበርሽ አይቻለሁ።',
                en: "Why didn't you reply? I saw you were online.",
                ti: 'ስለምንታይ ዘይመለስክለይ? ኦንላይን ከም ዝነበርኪ ርእየ እየ።',
              ),
            ),
          ],
        ),
        // ------------------------------------------------------ Choice
        ChoiceBeat(
          scene: _night,
          caption: Tx(
            am: 'ከምሽቱ 4 ሰዓት · 10 PM',
            en: '10 PM',
            ti: 'ሰዓት 4 ናይ ምሸት · 10 PM',
          ),
          image: 'assets/images/selam_night.jpg',
          promptAudio: '10_what_would_you_do',
          prompt: Tx(
            am: 'አንቺ ሰላምን ብትሆኚ ምን ትያለሽ?',
            en: 'If you were Selam, what would you say?',
            ti: 'ንስኺ ሰላም እንተትኸውኒ እንታይ ምበልኪ?',
          ),
          options: [
            // Path A: apologise and promise to reply faster.
            ReplyOption(
              trust: -10,
              approach: ReplyApproach.apologise,
              label: Tx(am: 'ይቅርታ መጠየቅ', en: 'Say sorry', ti: 'ይቕሬታ ምሕታት'),
              audio: 'a1_selam_reply',
              resultAudio: 'a_result',
              text: Tx(
                am: 'በጣም ይቅርታ፣ ከዚ በኋላ ቶሎ እመልሳለሁ።',
                en: "I'm so sorry. I'll reply faster from now on.",
                ti: 'ብጣዕሚ ይቕሬታ፡ ካብ ሕጂ ንደሓር ቀልጢፈ ክምልስ እየ።',
              ),
              reaction: Line(
                audio: 'a2_dawit_love',
                speaker: _dawit,
                message: true,
                Tx(
                  am: 'እሺ ጥሩ። እንደምትወጂኝ የማውቀው እንደዚ ስታረጊ ነው።',
                  en: 'Okay, good. This is how I know you love me.',
                  ti: 'ሕራይ ጽቡቕ። ከም እተፍቅርኒ ዝፈልጠሉ ከምዚ ክትገብሪ ከለኺ እዩ።',
                ),
              ),
              outcome: [
                Line(
                  image: 'assets/images/selam_phone.jpg',
                  audio: 'a3_rule',
                  Tx(
                    am: 'ሰላም ተረጋጋች። አሁን ግን አንድ ያልተጻፈ ሕግ ተቀምጧል፤ ከዚህ በኋላ ቶሎ ቶሎ መመለስ አለባት።',
                    en: 'Selam calms down. But now there is an unwritten rule: from now on, she has to reply fast.',
                    ti: 'ሰላም ተረጋግአት። ሕጂ ግን ሓደ ዘይተጻሕፈ ሕጊ ተቐሚጡ፤ ካብዚ ንደሓር ቀልጢፋ ክትምልስ ኣለዋ።',
                  ),
                ),
                Line(
                  image: 'assets/images/selam_studying.jpg',
                  audio: 'a4_available',
                  Tx(
                    am: 'በቀጣዮቹ ሳምንታት ሰላም ስልኳን ከእጇ አታስቀምጥም። ከጥናት ቡድኗ ጋር እያጠናች ስልኳ ሲጮህ አቋርጣ ወጥታ ትመልሳለች።',
                    en: 'Over the next weeks, Selam never puts her phone down. When it buzzes during her study group, she stops and steps out to answer.',
                    ti: 'ኣብ ዝቕጽሉ ሰሙናት ሰላም ተሌፎና ካብ ኢዳ ኣየውርደትን። ምስ ጉጅለ መጽናዕታ ክተጽንዕ ከላ ተሌፎና ምስ ደወለ፡ ኣቋሪጻ ወጺኣ ትምልስ።',
                  ),
                ),
                Line(
                  image: 'assets/images/selam_studying.jpg',
                  audio: 'a5_friends',
                  Tx(
                    am: 'ጓደኞቿ "ምን ሆነሻል?" ብለው ይጠይቋታል ግን ለማስረዳት ስለሚከብድ ዝም ትላለች።',
                    en: 'Her friends ask, "What\'s wrong with you?", but it\'s too hard to explain, so she stays quiet.',
                    ti: 'ኣዕሩኽታ "እንታይ ኮይንኪ?" ኢሎም ይሓትዋ፤ ግን ምግላጹ ስለ ዝኸበዳ ስቕ ትብል።',
                  ),
                ),
                Line(
                  image: 'assets/images/selam_studying.jpg',
                  audio: 'a6_dawit_who',
                  speaker: _dawit,
                  message: true,
                  Tx(
                    am: 'አሁን ከማን ጋር ነሽ? እስኪ ፎቶ ላኪልኝ።',
                    en: 'Who are you with right now? Send me a photo.',
                    ti: 'ሕጂ ምስ መን ኣለኺ? እስኪ ስእሊ ስደዲ።',
                  ),
                ),
                Line(
                  image: 'assets/images/selam_phone.jpg',
                  audio: 'a7_texts',
                  Tx(
                    am: 'የዳዊት መልእክቶች ከወትሮው እየበዙ ሄዱ። ጥያቄዎቹ ተደጋጋሚ ሆኑ።',
                    en: "Dawit's messages keep growing. His questions keep coming.",
                    ti: 'መልእኽትታት ዳዊት ካብ ቀደም ንላዕሊ እናበዝሑ ከዱ። ሕቶታቱ ተደጋገሙ።',
                  ),
                ),
                Line(
                  audio: 'a8_low_score',
                  // Panel: Selam with her mock exam, 42/100.
                  image: 'assets/images/selam_exam.jpg',
                  Tx(
                    am: 'አንድ ቀን ሰላም በሞዴል ፈተናዋ ዝቅተኛ ውጤት አመጣች። ሌሊቱን ሙሉ የዳዊትን መልእክት ስትጠብቅ እና ስትመልስ ስለነበር በደንብ አላነበበችም።',
                    en: "One day, Selam gets a low score on her mock exam. She spent the whole night waiting for and answering Dawit's messages, so she didn't study properly.",
                    ti: 'ሓደ መዓልቲ ሰላም ኣብ ሞዴል ፈተና ትሑት ውጽኢት ኣምጽአት። ለይቲ ምሉእ መልእኽቲ ዳዊት ክትጽበን ክትምልስን ስለ ዝሓደረት ጽቡቕ ኣየጽንዐትን።',
                  ),
                ),
                Line(
                  audio: 'a9_worried',
                  // Panel 4: Selam at night with her phone, thinking.
                  image: 'assets/images/selam_night.jpg',
                  bubble: PictureBubble(
                    Rect.fromLTRB(0.04, 0.11, 0.56, 0.31),
                    Tx(
                      am: 'ምን ሊለኝ ይሆን?',
                      en: 'What will he say?',
                      ti: 'እንታይ ክብለኒ ይኸውን?',
                    ),
                    // This version of the art has no bubble: draw one,
                    // trailing toward her head.
                    thoughtToward: Offset(0.45, 0.37),
                  ),
                  Tx(
                    am: 'አሁን ስልኳ በጠራ ቁጥር ትጨነቃለች። "ምን ሊለኝ ይሆን?" እያለች ታስባለች።',
                    en: 'Now every time her phone rings, she feels anxious. "What will he say?" she wonders.',
                    ti: 'ሕጂ ተሌፎና ኣብ ዝደወለ ቁጽሪ ልባ ትህርመም፤ ብሓጎስ ዘይኮነስ ብፍርሒ።',
                  ),
                ),
              ],
              result: Tx(
                am: 'ሰላም ሰላሟን አጣች። ጊዜዋ፣ ትኩረቷና ነጻነቷ የሷ ሳይሆን የዳዊት ሆኑ።',
                en: 'Selam lost her peace. Her time, her focus and her freedom became his, not hers.',
                ti: 'ሰላም ሰላማ ሰኣነት። ግዜኣ፡ ኣቓልቦኣን ናጽነታን ናታ ዘይኮነስ ናይ ዳዊት ኮነ።',
              ),
            ),
            // Path B: say she was reading, and keep her study time.
            ReplyOption(
              trust: 20,
              approach: ReplyApproach.boundary,
              label: Tx(am: 'ድንበር ማስቀመጥ', en: 'Set a boundary', ti: 'ደረት ምቕማጥ'),
              audio: 'b1_selam_reply',
              resultAudio: 'b_result',
              text: Tx(
                am: 'እያነበብኩ ነበር። ስጨርስ እመልስልሃለሁ።',
                en: "I was reading. I'll answer you when I'm done.",
                ti: 'ከጽንዕ ነይረ። ምስ ተመችኣኒ ክምልሰልካ እየ።',
              ),
              reaction: Line(
                audio: 'b2_waited',
                Tx(
                  am: 'ዳዊት ለትንሽ ጊዜ መልስ አልሰጠም። ከዚያም፦',
                  en: "For a while, Dawit doesn't reply. Then:",
                  ti: 'ዳዊት ንቑሩብ ግዜ መልሲ ኣይሃበን። ደሓር፦',
                ),
              ),
              outcome: [
                Line(
                  audio: 'b3_dawit_missed',
                  speaker: _dawit,
                  message: true,
                  Tx(
                    am: 'እሺ... ናፍቀሽኝ ነው።',
                    en: 'Okay... I just missed you.',
                    ti: 'ሕራይ... ናፊቐኪ እየ።',
                  ),
                ),
                Line(
                  image: 'assets/images/selam_phone.jpg',
                  audio: 'b4_next_morning',
                  Tx(
                    am: 'በማግስቱ ጠዋት ሰላም በፍቅር ጻፈችለት፦',
                    en: 'The next morning, Selam writes to him warmly:',
                    ti: 'ንጽባሒቱ ንግሆ ሰላም ብፍቕሪ ጸሓፈትሉ፦',
                  ),
                ),
                Line(
                  image: 'assets/images/selam_phone.jpg',
                  audio: 'b5_selam_message',
                  speaker: 'selam',
                  message: true,
                  Tx(
                    am: 'እኔም ናፍቀኸኛል። ግን ማታ ማታ የጥናት ሰዓቴ ነው። ስለዚህ ቀን ቀን እናውራ።',
                    en: "I missed you too. But evenings are my study time, so let's talk during the day.",
                    ti: 'ኣነውን ናፊቐካ። ግን ምሸት ምሸት ግዜ መጽናዕተይ እዩ። ስለዚ መዓልቲ መዓልቲ ንዘራረብ።',
                  ),
                ),
                Line(
                  image: 'assets/images/selam_studying.jpg',
                  audio: 'b6_study_time',
                  Tx(
                    am: 'ሰላም የማጥኛ ጊዜዋን ጠበቀች። ስልኳ እንዳያዘናጋት ብላ ሌላ ክፍል ውስጥ አስቀምጣ ታጠናለች፤ በሞዴል ፈተናዋም ጥሩ ውጤት አመጣች።',
                    en: "Selam protects her study time. She leaves her phone in another room so it can't distract her, and she does well on her mock exam.",
                    ti: 'ሰላም ግዜ መጽናዕታ ሓለወት። ተሌፎና ከየዘናግዓ ኣብ ካልእ ክፍሊ ኣቐሚጣ ተጽንዕ፤ ኣብ ሞዴል ፈተና ድማ ጽቡቕ ውጽኢት ኣምጽአት።',
                  ),
                ),
                Line(
                  image: 'assets/images/selam_phone.jpg',
                  audio: 'b7_respected',
                  Tx(
                    am: 'ዳዊት ውሳኔዋን አከበረ፣ ይህም ጥሩ ምልክት ነው። ከተናደደ ግን፣ ለሷ ጥሩ አለመሆኑን ያሳያል።',
                    en: "Dawit respects her decision, which is a good sign. If he had got angry, that would show he isn't good for her.",
                    ti: 'ዳዊት ውሳነኣ ኣኽቢሩ፡ እዚ ጽቡቕ ምልክት እዩ። እንተተቖጢዑ ግን፡ ንዓኣ ጽቡቕ ከም ዘይኮነ የርኢ።',
                  ),
                ),
              ],
              result: Tx(
                am: 'ሰላም ጊዜዋንና ሰላሟን ጠበቀች። ፍቅር እና ትምህርትም ቦታቸውን አገኙ።',
                en: 'Selam kept her time and her peace. Love and school each found their place.',
                ti: 'ሰላም ግዜኣን ሰላማን ሓለወት። ፍቕርን ትምህርትን ቦታኦም ረኸቡ።',
              ),
            ),
          ],
        ),
        // ------------------------------------------------------- Lesson
        LessonBeat(
          audio: ['l1_title', 'l2_happened', 'l3_signs', 'l4_protect'],
          title: Tx(
            am: 'ከልክ ያለፈ ፍቅርና ክትትል',
            en: 'Too much love, too much watching',
            ti: 'ካብ ዓቐን ንላዕሊ ፍቕርን ምክትታልን',
          ),
          happened: Tx(
            am: 'ዳዊት ገና ሳይተዋወቁ ብዙ ፍቅር፣ ስጦታና ገንዘብ ሰጣት። ከዚያም መቼ ኦንላይን እንደሆነች መከታተልና ወዲያው መልስ እንድትመልስ መጠየቅ ጀመረ። ይህ በመጀመሪያ ፍቅር ይመስላል፤ ግን የቁጥጥር ምልክት ሊሆን ይችላል።',
            en: 'Before they really knew each other, Dawit gave her lots of love, gifts and money. Then he started watching when she was online and expecting her to reply straight away. At first this looks like love, but it can be a sign of control.',
            ti: 'ዳዊት ገና ከይተፋለጡ ብዙሕ ፍቕሪ፡ ህያባትን ገንዘብን ሃባ። ደሓር መዓስ ኦንላይን ከም ዘላ ምክትታልን ብቕልጡፍ ክትምልስ ምሕታትን ጀመረ። እዚ ኣብ መጀመርታ ፍቕሪ ይመስል፤ ግን ምልክት ቁጽጽር ክኸውን ይኽእል።',
          ),
          signs: [
            Tx(
              am: 'ገና በደንብ ሳይተዋወቁ በየሰዓቱ መልእክትና ብዙ ስጦታዎች መስጠት',
              en: 'Messages every hour and lots of gifts before you really know each other',
              ti: 'ገና ጽቡቕ ከይተፋለጡ ኣብ ነፍሲ ወከፍ ሰዓት መልእኽትን ብዙሕ ህያባትን ምሃብ',
            ),
            Tx(
              am: '"እንደሌሎች ሴቶች አይደለሽም" የሚሉ ከልክ ያለፉ ውዳሴዎች',
              en: 'Over-the-top praise like "You\'re not like other girls"',
              ti: '"ከም ካልኦት ኣዋልድ ኣይኮንክን" ዝብሉ ካብ ዓቐን ዝሓለፉ ምንኣድ',
            ),
            Tx(
              am: 'መቼ ኦንላይን እንደሆንሽ መከታተልና ወዲያው መልስ መጠበቅ',
              en: "Watching when you're online and expecting an instant reply",
              ti: 'መዓስ ኦንላይን ከም ዘለኺ ምክትታልን ቅልጡፍ መልሲ ምጽባይን',
            ),
          ],
          protect: [
            Tx(
              am: 'ለራስሽ የሆነ የማጥኛና የእረፍት ጊዜ ወስኚ፤ ለሌላውም አሳውቂ።',
              en: 'Set your own study and rest time, and let him know.',
              ti: 'ንዓኺ ዝኸውን ግዜ (ናይ መጽናዕቲ፡ ናይ ዕረፍቲ) ወስኒ፤ ንኻልእ ሰብ ድማ ኣፍልጢ።',
            ),
            Tx(
              am: 'በቴሌግራም Settings › Privacy and Security በሚለው ክፍል "Last Seen & Online"ን ደብቂ።',
              en: 'In Telegram, hide "Last Seen & Online" under Settings › Privacy and Security.',
              ti: 'ኣብ ቴሌግራም "Last Seen & Online" ሕብኢ (Settings › Privacy and Security)።',
            ),
            Tx(
              am: 'ስጦታ ወይም ገንዘብ ውሳኔሽን እንዲገዛ አትፍቀጂ።',
              en: "Don't let gifts or money buy your decisions.",
              ti: 'ህያብ ወይ ገንዘብ ውሳነኺ ክገዝኦ ኣይተፍቅዲ።',
            ),
            Tx(
              am: 'የሚያከብርሽ ሰው ውሳኔሽን እንደሚያከብር ለይተሽ እወቂ።',
              en: 'Know that someone who respects you will respect your decisions.',
              ti: 'ዘኽብረኪ ሰብ "ምስ ተመችኣኪ ምለሲ" ከም ዝብለኪ ፍለጢ።',
            ),
          ],
        ),
      ],
    ),
  ],
);
