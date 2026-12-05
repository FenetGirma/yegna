import 'models.dart';

// Kids story 1: "ሜሮን እና የጣፋጩ ሚስጥር" (Meron and the sweet secret).
//
// The team's text, for ages 5–8, read together with a grown-up, with the
// team's Amharic recordings (assets/audio/kids/am/meron_*.mp3) and English
// ones made with ElevenLabs (assets/audio/kids/en/meron_*.mp3). The words
// follow the recordings: the neighbour is "ጋሽ ከበደ" (Gash Kebede) and Mum
// calls Meron "ሜሪ" once, as recorded. Afaan Oromoo and Tigrinya fall back
// to Amharic until translated.
//
// Pictures: img_skipping_rope (the team's three-panel page, cut into
// meron_rope_1-3.jpg, one panel per line), img_dinner_hug (meron_hug.jpg),
// img_trusted_adults (meron_trusted.jpg), img_neighbour_gate
// (meron_gate.jpg) and img_meron_bed (meron_bed.jpg; also, framed on her
// face, above the two activities after it). The three choices have their
// own pictures (meron_choice_hush/tell/no.jpg, cut from the team's sheet),
// and the happy ending has img_buna_tell (meron_buna.jpg). Every picture in
// panelsNeeded (story_kids_meron_v2.json) is in.

const _meron = 'meron';
const _mum = 'mum';
const _kebede = 'neighbour';

final meronChapter = Chapter(
  title: const Tx(am: 'ሜሮን እና የጣፋጩ ሚስጥር', en: 'Meron and the sweet secret'),
  // Shelf stamp: Meron and Abel (the first skipping-rope panel, cut to the
  // stamp's shape).
  image: 'assets/images/meron_cover.jpg',
  // Recorded in Amharic (the team) and English (ElevenLabs, from
  // tool/voiceover/meron_en.json).
  voiced: const {Lang.am, Lang.en},
  discussion: const [
    Tx(
      am: 'አንድ ትልቅ ሰው "ለእናትህ/ሽ እንዳትነግር/ሪ" ቢልህ/ሽ ምን ታደርጋለህ/ታደርጊያለሽ?',
      en: 'What would you do if a grown-up said "don\'t tell your mum"?',
    ),
    Tx(
      am: 'ሜሮን ምን ተሰማት? አንተም/አንቺም እንዲህ ተሰምቶህ/ሽ ያውቃል?',
      en: 'How did Meron feel? Have you ever felt like that?',
    ),
    Tx(
      am: 'የምታምናቸው ትልልቅ ሰዎች እነማን ናቸው? ሦስቱን ጥቀስ/ጥቀሺ።',
      en: 'Who are your trusted grown-ups? Name three.',
    ),
  ],
  practicePrompt: const Tx(
    am: 'ከሜሮን ጋር በአንድ ላይ ጮክ ብለን እንበል፦',
    en: "Let's say it out loud with Meron:",
  ),
  // The words to keep, as recorded ("words you should know").
  practice: const Tx(
    am: 'አይ፣ አመሰግናለሁ። የሚያስጨንቀኝን ሚስጥር አልደብቅም። ለማምነው ትልቅ ሰው እነግራለሁ።',
    en: "No, thank you. I won't hide a secret that worries me. I'll tell a grown-up I trust.",
  ),
  practiceAudio: 'meron_words',
  braveTitle: const Tx(am: 'የሜሮን የጉብዝና ኮከቦች', en: "Meron's brave stars"),
  starsAudio: 'meron_stars',
  braveStars: const [
    // Saying "No, thank you" out loud.
    BraveStar(
      Tx(
        am: 'ለትልቅ ሰውም ቢሆን በትሕትና "አይ" ማለት እችላለሁ።',
        en: 'I can say "no" politely, even to a grown-up.',
      ),
      StarFor.said,
    ),
    // Choosing to tell (or to say no and tell).
    BraveStar(
      Tx(am: 'የሚያስጨንቀኝ ሚስጥር ካለ እናገራለሁ።', en: 'If a secret worries me, I tell.'),
      StarFor.kind,
    ),
    // Page 1 teaches it; every child who reaches the end has it.
    BraveStar(
      Tx(am: 'የማምናቸውን ትልልቅ ሰዎች አውቃለሁ።', en: 'I know my trusted grown-ups.'),
      StarFor.finished,
    ),
  ],
  beats: const [
    // ------------------------------------- Page 1: Meron's trusted people
    NarrationBeat(
      Scene(Place.yard),
      // The fall (lines 3 and 4); lines 1 and 2 have their own panels.
      image: 'assets/images/meron_rope_3.jpg',
      caption: Tx(
        am: 'ገጽ 1 · የሜሮን ታማኝ ሰዎች',
        en: "Page 1 · Meron's trusted people",
      ),
      [
        Line(
          audio: 'meron_p1_l1',
          image: 'assets/images/meron_rope_1.jpg',
          Tx(
            am: 'ሜሮን የስድስት ዓመት ሕፃን ልጅ ናት። የቅርብ ጓደኛዋ አቤል የሰባት ዓመት ልጅ ነው።',
            en: 'Meron is six. Her best friend Abel is seven.',
          ),
        ),
        Line(
          audio: 'meron_p1_l2',
          image: 'assets/images/meron_rope_2.jpg',
          Tx(
            am: 'ከሰዓት በኋላ ሜሮንና አቤል ግቢ ውስጥ ገመድ እየዘለሉ ተጫወቱ።',
            en: 'In the afternoon, Meron and Abel played skipping rope in the yard.',
          ),
        ),
        Line(
          audio: 'meron_p1_l3',
          Tx(
            am: 'ሲጫወቱም ገመዱ የሜሮንን እግር ጠልፏት ወደቀች። አዲሱ ቢጫ ቀሚሷ ጭቃ በጭቃ ሆነ። ሜሮን ተጨነቀች።',
            en: "While they played, the rope caught Meron's foot and she fell. Her new yellow dress was covered in mud. Meron was worried.",
          ),
        ),
        Line(
          speaker: _meron,
          style: LineStyle.thought,
          audio: 'meron_p1_l4',
          Tx(am: 'ወይኔ! እማ ትቆጣኝ ይሆን?', en: 'Oh no! Will Mum be angry with me?'),
        ),
      ],
    ),
    NarrationBeat(Scene(Place.home), image: 'assets/images/meron_hug.jpg', [
      Line(
        audio: 'meron_p1_l5',
        Tx(
          am: 'ማታ እማዬ ለእራት ጠራቻት። ሜሮን የቆሸሸውን ቀሚሷን በእጇ ሸፍና ቀስ ብላ መጣች።',
          en: 'In the evening, Mum called her for dinner. Meron came slowly, covering her dirty dress with her hands.',
        ),
      ),
      Line(
        speaker: _meron,
        audio: 'meron_p1_l6',
        Tx(
          am: 'እማዬ… አንድ ነገር ልንገርሽ? ገመድ ስዘል ወደቅኩና አዲሱ ቀሚሴ ቆሸሸ።',
          en: 'Mum… can I tell you something? I fell while skipping, and my new dress got dirty.',
        ),
      ),
      Line(
        audio: 'meron_p1_l7',
        Tx(am: 'እማዬ ፈገግ ብላ ሜሮንን አቀፈቻት።', en: 'Mum smiled and hugged Meron.'),
      ),
      Line(
        speaker: _mum,
        audio: 'meron_p1_l8',
        Tx(
          am: 'ስለነገርሽኝ አመሰግናለሁ የኔ ውድ። ቀሚስ ይታጠባል፤ ዋናው አንቺ ደህና መሆንሽ ነው። አልተጎዳሽም አይደል?',
          en: "Thank you for telling me, my dear. A dress can be washed; what matters is that you're okay. You're not hurt, are you?",
        ),
      ),
      Line(
        audio: 'meron_p1_l9',
        Tx(
          am: 'ሜሮን ቀለል አላት። ከዚያም ቀኑን ሙሉ የሆነውን ሁሉ ለእናቷ ነገረቻት።',
          en: 'Meron felt lighter. Then she told Mum everything that happened that day.',
        ),
      ),
      Line(
        audio: 'meron_p1_l10',
        Tx(
          am: 'እናቷ ፀጉሯን እየደባበሰች እንዲህ አለቻት፦',
          en: 'Stroking her hair, Mum said:',
        ),
      ),
      Line(
        speaker: _mum,
        audio: 'meron_p1_l11',
        Tx(
          am: 'የኔ ልጅ፣ ትንሽም ሆነ ትልቅ፣ ቅር የሚያሰኝሽ ወይም የሚያስጨንቅሽ ነገር ካለ ሁልጊዜ ሳትፈሪ ንገሪኝ። ምንጊዜም እሰማሻለሁ።',
          en: 'My child, big or small, if anything bothers or worries you, always tell me without fear. I will always listen.',
        ),
      ),
      // Narrated, as recorded.
      Line(
        audio: 'meron_p1_l12',
        Tx(
          am: 'ሜሮን ፈገግ ብላ "እሺ እማ" አለቻት።',
          en: 'Meron smiled and said, "Okay, Mum."',
        ),
      ),
    ]),
    LearnBeat(
      scene: Scene(Place.home),
      // Meron with Mum, Dad, Grandma and her teacher.
      image: 'assets/images/meron_trusted.jpg',
      audio: 'meron_p1_learn',
      Tx(
        am: 'እናት፣ አባት፣ አያት፣ መምህር… እነዚህ የምናምናቸው ትልልቅ ሰዎች ናቸው። ቅር ሲለን ልንነግራቸው እንችላለን። ለሚወዱን ሰዎች ስንነግር ልባችን ቀለል ይላል።',
        en: 'Mum, Dad, Grandma, a teacher… these are grown-ups we trust. When something feels wrong, we can tell them. When we tell people who love us, our heart feels lighter.',
      ),
    ),

    // ----------------------------------- Page 2: Sweets from a neighbour
    NarrationBeat(
      Scene(Place.street),
      // Gash Kebede at his gate, holding out sweets.
      image: 'assets/images/meron_gate.jpg',
      caption: Tx(
        am: 'ገጽ 2 · ከጎረቤት የተሰጠ ከረሜላ',
        en: 'Page 2 · Sweets from a neighbour',
      ),
      [
        Line(
          audio: 'meron_p2_l1',
          Tx(
            am: 'ሜሮን ከትምህርት ቤት ወደ ቤት ስትመለስ በጋሽ ከበደ ቤት በኩል አለፈች። ጋሽ ከበደ ጎረቤታቸው ናቸው። ፈገግ እያሉ ሰላም አሏት።',
            en: "On her way home from school, Meron walked past Gash Kebede's house. Gash Kebede is their neighbour. He smiled and said hello.",
          ),
        ),
        Line(
          speaker: _kebede,
          audio: 'meron_p2_l2',
          Tx(
            am: 'ነይ ሜሮን! ከረሜላሽን ልስጥሽ!',
            en: 'Come, Meron! Here are your sweets!',
          ),
        ),
        Line(
          audio: 'meron_p2_l3',
          Tx(
            am: 'ከረሜላ ሰጧት። እንደዚህ ሲያደርጉ ሦስተኛ ቀናቸው ነው።',
            en: 'He gave her sweets. This was the third day he had done this.',
          ),
        ),
        Line(
          audio: 'meron_p2_l4',
          Tx(
            am: 'ከዚያም ጎንበስ ብለው በሹክሹክታ እንዲህ አሏት፦',
            en: 'Then he bent down and whispered:',
          ),
        ),
        Line(
          speaker: _kebede,
          style: LineStyle.whisper,
          audio: 'meron_p2_l5',
          Tx(
            am: 'ለእናትሽ እንዳትነግሪ እሺ ሜሪ። ይሄ የእኔ እና ያንቺ ሚስጥር ነው።',
            en: "Don't tell your mum, okay, Meri? This is our secret.",
          ),
        ),
        // Kept by the team: a real warning sign taught in body-safety
        // lessons. To confirm with the GBV mentor for ages 5–8.
        Line(
          speaker: _kebede,
          style: LineStyle.whisper,
          audio: 'meron_p2_l6',
          Tx(
            am: 'ነገ ደግሞ ብቻሽን ነይ፤ ቤት ውስጥ የሚያምር ነገር አሳይሻለሁ።',
            en: "Come back tomorrow, alone. I'll show you something nice inside the house.",
          ),
        ),
        Line(
          speaker: _kebede,
          style: LineStyle.whisper,
          audio: 'meron_p2_l7',
          Tx(
            am: 'ለእናትሽ ከተናገርሽ ግን ትቆጣሻለች።',
            en: "But if you tell your mum, she'll be angry with you.",
          ),
        ),
      ],
    ),
    NarrationBeat(Scene(Place.night), image: 'assets/images/meron_bed.jpg', [
      Line(
        audio: 'meron_p2_l8',
        Tx(
          am: 'ሜሮን ከረሜላውን በእጇ እንደጨበጠች ቀስ እያለች ወደ ቤት ሄደች። በጣም ጨነቃት።',
          en: 'Holding the sweets tight, Meron walked home slowly. She felt very worried.',
        ),
      ),
      // Two recordings, so two pages.
      Line(
        audio: 'meron_p2_l9a',
        Tx(
          am: 'በዚያ ምሽት እራቷን መብላት አልፈለገችም። ሌሊት እንቅልፍ እምቢ አላት።',
          en: "That night she didn't want to eat her dinner. She couldn't sleep.",
        ),
      ),
      Line(
        audio: 'meron_p2_l9b',
        Tx(
          am: 'የጋሽ ከበደ ቃላት በጆሮዋ ደጋግመው ይሰሙ ነበር፦',
          en: "Gash Kebede's words kept echoing in her ears:",
        ),
      ),
      // Drawn as fading whispers around Meron in bed.
      Line(
        style: LineStyle.echo,
        audio: 'meron_p2_l10',
        Tx(
          am: 'ብቻሽን ነይ… እንዳትነግሪ… ትቆጣሻለች…',
          en: "Come alone… don't tell… she'll be angry…",
        ),
      ),
    ]),
    // Tap the worrying words, then "How did Meron feel?".
    NoticeBeat(
      scene: Scene(Place.night),
      // Meron's worried face (the bedtime picture, as a strip).
      image: 'assets/images/meron_bed.jpg',
      prompt: Tx(
        am: 'ሜሮንን ያስጨነቋት ቃላት የትኞቹ ናቸው? ንኩአቸው።',
        en: 'Which words made Meron worried? Tap them.',
      ),
      praise: false,
      items: [
        NoticeItem(
          isOff: true,
          text: Tx(am: 'ብቻሽን ነይ', en: 'Come alone'),
          why: Tx(
            am: 'ልክ ነው! ይህ የሚያስጨንቅ ቃል ነው።',
            en: 'Yes! That is a worrying word.',
          ),
        ),
        NoticeItem(
          isOff: true,
          text: Tx(am: 'እንዳትነግሪ', en: "Don't tell"),
          why: Tx(
            am: 'ልክ ነው! ይህ የሚያስጨንቅ ቃል ነው።',
            en: 'Yes! That is a worrying word.',
          ),
        ),
        NoticeItem(
          isOff: true,
          text: Tx(am: 'ትቆጣሻለች', en: "She'll be angry"),
          why: Tx(
            am: 'ልክ ነው! ይህ የሚያስጨንቅ ቃል ነው።',
            en: 'Yes! That is a worrying word.',
          ),
        ),
        NoticeItem(
          isOff: false,
          text: Tx(am: 'ሰላም', en: 'Hello'),
          why: Tx(
            am: '"ሰላም" ደግ ቃል ነው። ሌላውን ፈልጉ።',
            en: '"Hello" is a kind word. Find the others.',
          ),
        ),
      ],
      feeler: _meron,
      feelPrompt: Tx(am: 'ሜሮን ምን ተሰማት?', en: 'How did Meron feel?'),
      // The question and the four feelings, read aloud.
      feelAudio: 'meron_feel_prompt',
      feelings: {Feeling.worried, Feeling.scared, Feeling.confused},
      feelingWhy: Tx(
        am: 'ሁሉም ስሜቶች ጥሩ ናቸው። የጭንቀት ስሜት ሊነግረን የሚፈልገው ነገር አለ።',
        en: 'All feelings are okay. A worried feeling is trying to tell us something.',
      ),
      feelWhyAudio: 'meron_feel_after',
    ),
    LearnBeat(
      scene: Scene(Place.night),
      audio: 'meron_p2_learn',
      Tx(
        am: 'አንድ ሰው "ብቻሽን ነይ"፣ "ለማንም እንዳትነግሪ" ወይም "ብትናገሪ ይቆጡሻል" ካለ፣ ያ የሚያስጨንቅ ሚስጥር ነው። እንዲህ ያለውን ሚስጥር ለታማኝ ሰዎቻችን መንገር አለብን።',
        en: 'If someone says "come alone", "don\'t tell anyone" or "they\'ll be angry if you tell", that is a worrying secret. We must tell worrying secrets to our trusted grown-ups.',
      ),
    ),

    // --------------------------------- Page 3: What should Meron do?
    // The replies as recorded, with their letters (ሀ, ለ, ሐ).
    ChoiceBeat(
      scene: Scene(Place.night),
      caption: Tx(
        am: 'ገጽ 3 · ሜሮን ምን ማድረግ አለባት?',
        en: 'Page 3 · What should Meron do?',
      ),
      prompt: Tx(am: 'ሜሮን ምን ማድረግ አለባት?', en: 'What should Meron do?'),
      promptAudio: 'meron_p3_prompt',
      options: [
        // Gentle: no blame, and back to the choice.
        ReplyOption(
          picture: ChoicePicture.hush,
          image: 'assets/images/meron_choice_hush.jpg',
          trust: -10,
          audio: 'meron_p3_opt_a',
          text: Tx(
            am: 'ሀ. ሚስጥሩን መደበቅ አለባት',
            en: 'A. She should keep the secret',
          ),
          reaction: Line(
            audio: 'meron_p3_a',
            Tx(
              am: 'ሜሮን ለማንም አልተናገረችም። በየቀኑ ጭንቀቷ እየከበደ ሄደ። ሜሮን ሌላ ምን ማድረግ እንደምትችል እንይ።',
              en: "Meron didn't tell anyone. Every day, the worry got heavier. Let's see what else Meron can do.",
            ),
          ),
        ),
        ReplyOption(
          picture: ChoicePicture.tell,
          image: 'assets/images/meron_choice_tell.jpg',
          trust: 20,
          audio: 'meron_p3_opt_b',
          text: Tx(am: 'ለ. ለእናቷ መናገር አለባት', en: 'B. She should tell her mum'),
          reaction: Line(
            audio: 'meron_p3_b',
            Tx(am: 'ሜሮን እናቷን ፍለጋ ሄደች።', en: 'Meron went to find her mum.'),
          ),
        ),
        ReplyOption(
          picture: ChoicePicture.sayNo,
          image: 'assets/images/meron_choice_no.jpg',
          trust: 20,
          audio: 'meron_p3_opt_c',
          text: Tx(
            am: 'ሐ. "አይ፣ አመሰግናለሁ" ብላ ወደ ቤት መሄድ አለባት',
            en: 'C. She should say "No, thank you" and go home',
          ),
          reaction: Line(
            audio: 'meron_p3_c',
            Tx(
              am: 'ሜሮን ጎበዝ እንደሆነች ተሰማት። ከዚያም ለእናቷ ነገረቻት።',
              en: 'Meron felt brave. Then she told her mum.',
            ),
          ),
        ),
      ],
    ),

    // ------------------------------------------ Page 4: Telling Mum
    // After a brave choice (telling, or saying no and telling).
    UnlockBeat(
      minTrust: 10,
      scene: Scene(Place.home),
      // The coffee ceremony: Meron telling Mum.
      image: 'assets/images/meron_buna.jpg',
      caption: Tx(am: 'ገጽ 4 · ለእናቷ መንገር', en: 'Page 4 · Telling Mum'),
      lines: [
        Line(
          audio: 'meron_p4_l1',
          Tx(
            am: 'የሜሮን እናት ቡና እየቀዳች ነው፤ ቤቱ በዕጣን ሽታ ተሞልቷል።',
            en: "Meron's mum is pouring buna; the house smells of incense.",
          ),
        ),
        Line(
          audio: 'meron_p4_l2',
          Tx(am: 'ሜሮን እናቷ አጠገብ ተቀመጠች።', en: 'Meron sat down next to her mum.'),
        ),
        Line(
          speaker: _meron,
          audio: 'meron_p4_l3',
          Tx(am: 'እማዬ፣ አንድ ነገር ልንገርሽ?', en: 'Mum, can I tell you something?'),
        ),
        Line(
          audio: 'meron_p4_l4',
          Tx(
            am: 'ስለ ከረሜላውና ስለ ሚስጥሩ ነገረቻት።',
            en: 'She told her about the sweets and the secret.',
          ),
        ),
        Line(
          audio: 'meron_p4_l5',
          Tx(
            am: 'እናቷ ጀበናውን አስቀምጣ ሜሮንን አቅፋ ሳመቻት።',
            en: 'Mum put down the jebena, hugged Meron and kissed her.',
          ),
        ),
        Line(
          speaker: _mum,
          audio: 'meron_p4_l6',
          Tx(
            am: 'ስለነገርሽኝ አመሰግናለሁ የኔ ቆንጆ ልጅ። ትክክለኛ ነገር ነው ያደረግሽው።',
            en: 'Thank you for telling me, my lovely girl. You did the right thing.',
          ),
        ),
        Line(
          speaker: _mum,
          audio: 'meron_p4_l7',
          Tx(
            am: 'አልቆጣሽም የኔ ልጅ። እንዲህ ያለ ሚስጥር ስትነግሪኝ ደስ ይለኛል። ጋሽ ከበደ ያሉሽ ነገር ትክክል አይደለም፤ አንቺ ምንም ጥፋት የለብሽም።',
            en: "I'm not angry, my child. I'm glad when you tell me a secret like this. What Gash Kebede said to you is not right. None of this is your fault.",
          ),
        ),
        Line(
          speaker: _mum,
          audio: 'meron_p4_l8',
          Tx(
            am: 'ከእንግዲህ በኋላ እንዲህ የሚልሽ ሰው ካለ ለእኔ፣ ለአባትሽ ወይም ለአያትሽ ቶሎ ተናገሪ እሺ?',
            en: 'From now on, if anyone talks to you like this, tell me, Dad or Grandma right away, okay?',
          ),
        ),
        Line(
          audio: 'meron_p4_l9',
          Tx(
            am: 'ሜሮን ባደረገችው ነገር ደስታ ተሰማት።',
            en: 'Meron felt happy about what she did.',
          ),
        ),
      ],
    ),
  ],
);
