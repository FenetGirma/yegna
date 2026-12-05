import '../l10n/lang.dart';

/// Prevention questions for the Ask tab's legal assistant: "is there a law,
/// before this happens?". Tapping one sends it to the AI in the app language.
///
/// The Afaan Oromoo and Tigrinya wording is a first draft and must be
/// reviewed by native speakers before release, like the rest of the app.
const lawQuestions = <Tx>[
  Tx(
    am: 'ቤተሰቦቼ 18 ዓመት ሳይሞላኝ ሊድሩኝ እያሰቡ ነው። ይህን የሚያስቆም ሕግ አለ?',
    en: 'My family is planning to marry me off before I turn 18. Is there a law that can stop it?',
    om: 'Maatiin koo osoo umuriin koo waggaa 18 hin guutin na heerumsiisuuf karoorfataa jiru. Seerri kana dhaabu jiraa?',
    ti: 'ስድራይ ቅድሚ 18 ዓመት ምምላአይ ክምርዑኒ ይሓስቡ ኣለዉ። ነዚ ዘቋርጽ ሕጊ ኣሎ ድዩ?',
  ),
  Tx(
    am: 'ዘመዶቻችን ልጄን ሊገርዟት ይፈልጋሉ። ይህን የሚከለክል ሕግ አለ? ከመፈጸሙ በፊት ለማን ማሳወቅ እችላለሁ?',
    en: 'Relatives want to circumcise my daughter. Is there a law against it, and who can I tell before it happens?',
    om: "Firoonni keenya intala koo dhaqna qabuu barbaadu. Seerri kana dhorku jiraa? Osoo hin raawwatamin eenyuuf himuu danda'a?",
    ti: 'ኣዝማድና ንጓለይ ክገዝሩዋ ይደልዩ። ነዚ ዝኽልክል ሕጊ ኣሎ ድዩ? ቅድሚ ምፍጻሙ ንመን ክሕብር እኽእል?',
  ),
  Tx(
    am: 'ባለቤቴ እንደሚደበድበኝ ያስፈራራኛል። ጉዳት ከማድረሱ በፊት ሕጉ ይጠብቀኛል?',
    en: 'My husband threatens to beat me. Does the law protect me before he actually hurts me?',
    om: 'Abbaan manaa koo akka na rukutu na doorsisaa jira. Osoo miidhaan hin geessisin seerri na eegaa?',
    ti: 'ሰብኣየይ ክወቕዓኒ ምዃኑ የፈራርሓኒ ኣሎ። ቅድሚ ጉድኣት ምብጽሑ ሕጊ ይከላኸለለይ ድዩ?',
  ),
  Tx(
    am: 'ለጋብቻ ሊጠልፉኝ እንዳሰቡ ሰማሁ። ሕጉ ምን ይላል? እንዴት መከላከል እችላለሁ?',
    en: 'I heard someone plans to abduct me for marriage. What does the law say, and how can I prevent it?',
    om: "Gaa'elaaf na butuuf akka karoorfatan dhagahe. Seerri maal jedha? Akkamitti ittisuu danda'a?",
    ti: 'ንመርዓ ክጠልፉኒ ከም ዝሓሰቡ ሰሚዐ። ሕጊ እንታይ ይብል? ብኸመይ ክከላኸል እኽእል?',
  ),
  Tx(
    am: 'ውጭ አገር አጠራጣሪ የሥራ እድል ቀረበልኝ። ከሕገወጥ የሰዎች ዝውውር የሚጠብቀኝ ሕግ ምን ይላል?',
    en: 'I was offered a suspicious job abroad. What does the anti-trafficking law say to protect me?',
    om: 'Biyya alaatti carraan hojii shakkisiisaa naaf dhihaateera. Seerri daldala namaa irraa na eegu maal jedha?',
    ti: 'ኣብ ወጻኢ ዘጠራጥር ናይ ስራሕ ዕድል ቀሪቡለይ። ካብ ዘይሕጋዊ ዝውውር ሰባት ዝከላኸለለይ ሕጊ እንታይ ይብል?',
  ),
  Tx(
    am: 'አለቃዬ ወሲባዊ ጥያቄ እያቀረበ ያስጨንቀኛል። ይህን የሚከለክል ሕግ አለ?',
    en: 'My boss keeps pressuring me for sexual favours. Is there a law against this?',
    om: 'Itti gaafatamaan koo hojii irratti gaaffii saalaa natti dhiyeessee na dhiphisaa jira. Seerri kana dhorku jiraa?',
    ti: 'ሓላፊየይ ጾታዊ ሕቶ እናቕረበ የጨንቐኒ ኣሎ። ነዚ ዝኽልክል ሕጊ ኣሎ ድዩ?',
  ),
];
