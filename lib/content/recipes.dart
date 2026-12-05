import 'dart:ui' show Color;

import 'models.dart';

/// Recipes for Tarik Kitchen (MVP 17/20): the page Quick exit jumps to. It
/// has to hold up as a real cooking app if someone taps around, so every
/// recipe opens with real ingredients and steps.
///
/// English and Amharic; names and short blurbs also in Afaan Oromoo and
/// Tigrinya where drafted (the rest falls back to Amharic). For
/// native-speaker review.

enum RecipeCategory { stews, fasting, breakfast, drinks }

enum RecipeLevel { easy, medium }

/// How a dish is painted (top-down), since there are no food photos.
enum DishStyle { platter, bowl, coffee }

class DishArt {
  const DishArt({
    required this.style,
    required this.colors,
    required this.background,
    this.flecks,
    this.eggs = false,
    this.injeraBits = false,
  });

  final DishStyle style;

  /// Platter: one colour per stew (the last sits in the middle).
  /// Bowl: the stew. Coffee: the coffee.
  final List<Color> colors;

  /// Soft tile behind the dish.
  final Color background;

  /// Bowl: small bits in the stew (greens, chilli).
  final Color? flecks;

  /// Bowl: halved boiled eggs on top (doro wat).
  final bool eggs;

  /// Bowl: torn injera pieces (firfir).
  final bool injeraBits;
}

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.blurb,
    required this.minutes,
    required this.servings,
    required this.rating,
    required this.level,
    required this.categories,
    required this.art,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final Tx name;
  final Tx blurb;
  final int minutes;
  final int servings;
  final double rating;
  final RecipeLevel level;
  final Set<RecipeCategory> categories;
  final DishArt art;
  final List<Tx> ingredients;
  final List<Tx> steps;
}

/// The "Recipe of the day".
Recipe get recipeOfTheDay => kitchenRecipes.first;

const kitchenRecipes = [
  Recipe(
    id: 'beyaynetu',
    minutes: 90,
    servings: 4,
    rating: 4.9,
    level: RecipeLevel.medium,
    categories: {RecipeCategory.fasting, RecipeCategory.stews},
    art: DishArt(
      style: DishStyle.platter,
      background: Color(0xFFF6E7D3),
      colors: [
        Color(0xFFE0913A), // shiro
        Color(0xFFB8401F), // misir
        Color(0xFF4E7A33), // gomen
        Color(0xFFE8B43C), // atkilt
        Color(0xFFC9502E), // tomato salad
        Color(0xFF8A9A3B), // salad, middle
      ],
    ),
    name: Tx(
      am: 'በያይነቱ',
      en: 'Beyaynetu platter',
      om: 'Bayyaynatuu',
      ti: 'በያይነቱ',
    ),
    blurb: Tx(
      am: 'በእንጀራ ላይ የተለያዩ የጾም ወጦች።',
      en: 'A colourful fasting plate: several stews on injera.',
    ),
    ingredients: [
      Tx(am: 'እንጀራ', en: 'Injera'),
      Tx(am: 'ሽሮ ወጥ', en: 'Shiro wat'),
      Tx(am: 'ምስር ወጥ', en: 'Misir wat'),
      Tx(am: 'ጎመን', en: 'Gomen'),
      Tx(
        am: 'አትክልት (ድንች፣ ካሮት፣ ጥቅል ጎመን)',
        en: 'Atkilt (potato, carrot and cabbage)',
      ),
      Tx(am: 'ሰላጣ', en: 'Salad'),
    ],
    steps: [
      Tx(am: 'እያንዳንዱን ወጥ ለየብቻ ያዘጋጁ።', en: 'Make each stew separately.'),
      Tx(
        am: 'ትልቅ እንጀራ በሰፊ ሰሀን ላይ ያንጥፉ።',
        en: 'Lay a large injera on a wide plate.',
      ),
      Tx(
        am: 'ወጦቹን በክብ አድርገው በእንጀራው ላይ ያስቀምጡ።',
        en: 'Spoon the stews in a circle on the injera.',
      ),
      Tx(am: 'ሰላጣውን መሃል ላይ ያድርጉ።', en: 'Put the salad in the middle.'),
      Tx(
        am: 'ተጨማሪ እንጀራ ጠቅልለው ከጎን ያቅርቡ።',
        en: 'Serve with extra injera, rolled up, on the side.',
      ),
    ],
  ),
  Recipe(
    id: 'shiro',
    minutes: 35,
    servings: 4,
    rating: 4.8,
    level: RecipeLevel.easy,
    categories: {RecipeCategory.stews, RecipeCategory.fasting},
    art: DishArt(
      style: DishStyle.bowl,
      background: Color(0xFFFBE8D2),
      colors: [Color(0xFFD98A3A)],
      flecks: Color(0xFF6E8F3A),
    ),
    name: Tx(am: 'ሽሮ ወጥ', en: 'Shiro wat', om: 'Shiroo', ti: 'ሽሮ'),
    blurb: Tx(
      am: 'በበርበሬ የተሰራ ለስላሳ የሽምብራ ወጥ።',
      en: 'Smooth chickpea stew with berbere.',
      om: 'Ittoo shimbiraa laafaa barbaree wajjin.',
      ti: 'ብበርበረ ዝተሰርሐ ልሙጽ ጸብሒ ዓተር።',
    ),
    ingredients: [
      Tx(am: '1 ኩባያ የሽሮ ዱቄት', en: '1 cup shiro powder'),
      Tx(am: '2 ቀይ ሽንኩርት፣ በደቃቁ የተከተፈ', en: '2 red onions, finely chopped'),
      Tx(am: '3 ፍሬ ነጭ ሽንኩርት፣ የተደቀቀ', en: '3 cloves garlic, crushed'),
      Tx(am: '1 ቲማቲም፣ የተከተፈ', en: '1 tomato, chopped'),
      Tx(am: '1/4 ኩባያ ዘይት', en: '1/4 cup oil'),
      Tx(am: '3 ኩባያ ውሃ', en: '3 cups water'),
      Tx(am: 'ጨው', en: 'Salt'),
    ],
    steps: [
      Tx(
        am: 'ሽንኩርቱን ያለ ዘይት እስኪለሰልስ ያብስሉ፤ ከዚያ ዘይቱን ይጨምሩ።',
        en: 'Cook the onion in a dry pot until soft, then add the oil.',
      ),
      Tx(
        am: 'ነጭ ሽንኩርቱንና ቲማቲሙን ጨምረው 5 ደቂቃ ያብስሉ።',
        en: 'Add the garlic and tomato and cook for 5 minutes.',
      ),
      Tx(
        am: 'ውሃውን ጨምረው እንዲፈላ ያድርጉ።',
        en: 'Pour in the water and bring it to a simmer.',
      ),
      Tx(
        am: 'እንዳይጓጉል የሽሮ ዱቄቱን ቀስ እያሉ እያማሰሉ ይጨምሩ።',
        en: "Whisk in the shiro powder slowly so it doesn't form lumps.",
      ),
      Tx(
        am: 'እስኪወፍር ድረስ እያማሰሉ 15–20 ደቂቃ ያብስሉ። በጨው ያጣፍጡ።',
        en: 'Simmer for 15–20 minutes, stirring, until thick and smooth. Season with salt.',
      ),
    ],
  ),
  Recipe(
    id: 'doro',
    minutes: 120,
    servings: 6,
    rating: 4.9,
    level: RecipeLevel.medium,
    categories: {RecipeCategory.stews},
    art: DishArt(
      style: DishStyle.bowl,
      background: Color(0xFFF5D9CC),
      colors: [Color(0xFF8E2A14)],
      eggs: true,
    ),
    name: Tx(am: 'ዶሮ ወጥ', en: 'Doro wat', om: 'Ittoo lukkuu', ti: 'ጸብሒ ደርሆ'),
    blurb: Tx(
      am: 'በቀስታ የበሰለ የበዓል የዶሮ ወጥ ከእንቁላል ጋር።',
      en: 'Slow-cooked festive chicken stew with eggs.',
    ),
    ingredients: [
      Tx(am: '1 ዶሮ፣ የተበለተ', en: '1 chicken, cut into pieces'),
      Tx(am: '6 ቀይ ሽንኩርት፣ በደቃቁ የተከተፈ', en: '6 red onions, finely chopped'),
      Tx(am: '1/4 ኩባያ በርበሬ', en: '1/4 cup berbere'),
      Tx(am: '1/3 ኩባያ ንጥር ቅቤ', en: '1/3 cup niter kibbeh (spiced butter)'),
      Tx(am: '4 ፍሬ ነጭ ሽንኩርትና ዝንጅብል', en: '4 cloves garlic and some ginger'),
      Tx(am: '6 የተቀቀለ እንቁላል', en: '6 boiled eggs'),
      Tx(am: '1 ሎሚ፣ ጨው', en: '1 lemon, salt'),
    ],
    steps: [
      Tx(
        am: 'ዶሮውን በሎሚና በጨው ውሃ ያጥቡ።',
        en: 'Rinse the chicken in water with lemon and salt.',
      ),
      Tx(
        am: 'ሽንኩርቱን ያለ ዘይት ቀስ ብለው ለ30 ደቂቃ ያብስሉ።',
        en: 'Cook the onions slowly, without oil, for about 30 minutes.',
      ),
      Tx(
        am: 'ቅቤውንና በርበሬውን ጨምረው 10 ደቂቃ ያብስሉ።',
        en: 'Add the butter and berbere and cook for 10 minutes.',
      ),
      Tx(
        am: 'ነጭ ሽንኩርቱን፣ ዝንጅብሉን፣ ዶሮውንና ትንሽ ውሃ ጨምረው 40 ደቂቃ ያብስሉ።',
        en: 'Add the garlic, ginger, chicken and a little water. Simmer for 40 minutes.',
      ),
      Tx(
        am: 'እንቁላሉን ልጠው ጨምረው 10 ደቂቃ ያብስሉ።',
        en: 'Add the peeled eggs and cook for 10 more minutes.',
      ),
    ],
  ),
  Recipe(
    id: 'misir',
    minutes: 45,
    servings: 4,
    rating: 4.7,
    level: RecipeLevel.easy,
    categories: {RecipeCategory.stews, RecipeCategory.fasting},
    art: DishArt(
      style: DishStyle.bowl,
      background: Color(0xFFF8DCD2),
      colors: [Color(0xFFB23F1E)],
      flecks: Color(0xFF8A2E14),
    ),
    name: Tx(
      am: 'ምስር ወጥ',
      en: 'Misir wat',
      om: 'Ittoo misiraa',
      ti: 'ጸብሒ ብርስን',
    ),
    blurb: Tx(
      am: 'በሽንኩርትና በቅመም በቀስታ የበሰለ ቀይ ምስር።',
      en: 'Red lentils slow-cooked with onion and spice.',
      om: "Misira diimaa qullubbii fi mi'eessituu wajjin suuta bilchaate.",
      ti: 'ብሽጉርቲን ቅመማትን ብቐስታ ዝበሰለ ቀይሕ ብርስን።',
    ),
    ingredients: [
      Tx(am: '2 ኩባያ ቀይ ምስር፣ የታጠበ', en: '2 cups red lentils, rinsed'),
      Tx(am: '2 ቀይ ሽንኩርት፣ የተከተፈ', en: '2 red onions, chopped'),
      Tx(am: '3 የሾርባ ማንኪያ በርበሬ', en: '3 tbsp berbere'),
      Tx(am: '4 ፍሬ ነጭ ሽንኩርት', en: '4 cloves garlic'),
      Tx(am: '1 የሻይ ማንኪያ ዝንጅብል', en: '1 tsp ginger'),
      Tx(am: '1/3 ኩባያ ዘይት', en: '1/3 cup oil'),
      Tx(am: '4 ኩባያ ውሃ፣ ጨው', en: '4 cups water, salt'),
    ],
    steps: [
      Tx(
        am: 'ሽንኩርቱን ያለ ዘይት ያብስሉ፤ ሲለሰልስ ዘይቱን ይጨምሩ።',
        en: 'Cook the onion in a dry pot. Once soft, add the oil.',
      ),
      Tx(
        am: 'በርበሬውን፣ ነጭ ሽንኩርቱንና ዝንጅብሉን ጨምረው 5 ደቂቃ ያብስሉ።',
        en: 'Stir in the berbere, garlic and ginger and cook for 5 minutes.',
      ),
      Tx(am: 'ምስሩንና ውሃውን ይጨምሩ።', en: 'Add the lentils and water.'),
      Tx(
        am: 'ምስሩ እስኪበስል እያማሰሉ 25–30 ደቂቃ ያብስሉ።',
        en: 'Simmer for 25–30 minutes, stirring, until the lentils are soft.',
      ),
      Tx(
        am: 'በጨው ያጣፍጡ፤ በእንጀራ ያቅርቡ።',
        en: 'Season with salt and serve with injera.',
      ),
    ],
  ),
  Recipe(
    id: 'gomen',
    minutes: 25,
    servings: 4,
    rating: 4.6,
    level: RecipeLevel.easy,
    categories: {RecipeCategory.fasting},
    art: DishArt(
      style: DishStyle.bowl,
      background: Color(0xFFE3EDD9),
      colors: [Color(0xFF4C7A33)],
      flecks: Color(0xFF2F5424),
    ),
    name: Tx(am: 'ጎመን', en: 'Gomen', om: 'Raafuu', ti: 'ሓምሊ'),
    blurb: Tx(
      am: 'በነጭ ሽንኩርትና በዝንጅብል የተሰራ ጎመን።',
      en: 'Collard greens with garlic and ginger.',
      om: 'Raafuu qullubbii adii fi jinjibiila wajjin.',
      ti: 'ሓምሊ ብጻዕዳ ሽጉርትን ጅንጅብልን።',
    ),
    ingredients: [
      Tx(am: '1 እስር ጎመን፣ የተከተፈ', en: '1 bunch collard greens, chopped'),
      Tx(am: '1 ቀይ ሽንኩርት', en: '1 red onion'),
      Tx(am: '3 ፍሬ ነጭ ሽንኩርት', en: '3 cloves garlic'),
      Tx(am: '1 የሻይ ማንኪያ ዝንጅብል', en: '1 tsp ginger'),
      Tx(am: '2 ቃሪያ', en: '2 green chillies'),
      Tx(am: '3 የሾርባ ማንኪያ ዘይት', en: '3 tbsp oil'),
      Tx(am: 'ጨው', en: 'Salt'),
    ],
    steps: [
      Tx(
        am: 'ጎመኑን አጥበው በደቃቁ ይክተፉ።',
        en: 'Wash the greens and chop them finely.',
      ),
      Tx(am: 'ሽንኩርቱን በዘይት ያቁላሉ።', en: 'Soften the onion in the oil.'),
      Tx(am: 'ነጭ ሽንኩርቱንና ዝንጅብሉን ይጨምሩ።', en: 'Add the garlic and ginger.'),
      Tx(
        am: 'ጎመኑን በትንሽ ውሃ ጨምረው ከድነው 15 ደቂቃ ያብስሉ።',
        en: 'Add the greens with a splash of water, cover and cook for 15 minutes.',
      ),
      Tx(
        am: 'ቃሪያውንና ጨውን ጨምረው ያቅርቡ።',
        en: 'Stir in the chillies and salt, and serve.',
      ),
    ],
  ),
  Recipe(
    id: 'firfir',
    minutes: 20,
    servings: 2,
    rating: 4.7,
    level: RecipeLevel.easy,
    categories: {RecipeCategory.breakfast},
    art: DishArt(
      style: DishStyle.bowl,
      background: Color(0xFFF7E3CF),
      colors: [Color(0xFFC0532A)],
      injeraBits: true,
    ),
    name: Tx(am: 'ፍርፍር', en: 'Firfir', om: 'Firfir', ti: 'ፍርፍር'),
    blurb: Tx(
      am: 'በበርበሬና በቅቤ የተለወሰ እንጀራ፤ ለቁርስ።',
      en: 'Torn injera tossed in spiced butter. A breakfast favourite.',
    ),
    ingredients: [
      Tx(am: '3 እንጀራ፣ የተቆራረሰ', en: '3 injera, torn into pieces'),
      Tx(am: '1 ቀይ ሽንኩርት', en: '1 red onion'),
      Tx(am: '2 የሾርባ ማንኪያ በርበሬ', en: '2 tbsp berbere'),
      Tx(am: '3 የሾርባ ማንኪያ ቅቤ ወይም ዘይት', en: '3 tbsp butter or oil'),
      Tx(am: '1 ቲማቲም', en: '1 tomato'),
      Tx(am: '1/2 ኩባያ ውሃ', en: '1/2 cup water'),
    ],
    steps: [
      Tx(am: 'ሽንኩርቱን በቅቤ ያቁላሉ።', en: 'Soften the onion in the butter.'),
      Tx(
        am: 'በርበሬውንና ቲማቲሙን ጨምረው 5 ደቂቃ ያብስሉ።',
        en: 'Add the berbere and tomato and cook for 5 minutes.',
      ),
      Tx(
        am: 'ውሃውን ጨምረው ወጥ እንዲሆን ያድርጉ።',
        en: 'Add the water to make a light sauce.',
      ),
      Tx(
        am: 'የተቆራረሰውን እንጀራ ጨምረው እስኪዋሃድ ያማስሉ።',
        en: 'Toss in the torn injera until every piece is coated.',
      ),
      Tx(am: 'ሞቅ እንዳለ ያቅርቡ።', en: 'Serve warm.'),
    ],
  ),
  Recipe(
    id: 'buna',
    minutes: 30,
    servings: 6,
    rating: 4.9,
    level: RecipeLevel.easy,
    categories: {RecipeCategory.drinks},
    art: DishArt(
      style: DishStyle.coffee,
      background: Color(0xFFEDE1D3),
      colors: [Color(0xFF4A2C1D)],
    ),
    name: Tx(am: 'ቡና', en: 'Buna (coffee)', om: 'Buna', ti: 'ቡን'),
    blurb: Tx(
      am: 'በባህላዊ መንገድ ቁሉት፣ ፍጩት፣ አፍሉት።',
      en: 'Roast, grind and brew the traditional way.',
      om: 'Akka aadaatti waadi, daakii, danfisi.',
      ti: 'ብባህላዊ መንገዲ ቁልዩ፣ ጥሓኑ፣ ኣፍልሑ።',
    ),
    ingredients: [
      Tx(am: '1 ኩባያ ጥሬ ቡና', en: '1 cup green coffee beans'),
      Tx(am: 'ውሃ', en: 'Water'),
      Tx(am: 'ስኳር (ከፈለጉ)', en: 'Sugar (optional)'),
      Tx(am: 'ዕጣን (ከፈለጉ)', en: 'Incense (optional)'),
    ],
    steps: [
      Tx(
        am: 'ቡናውን አጥበው በምጣድ ላይ እስኪጠቁር ድረስ ይቁሉ።',
        en: 'Wash the beans and roast them in a pan until dark and shiny.',
      ),
      Tx(
        am: 'የተቆላውን ቡና ይውቀጡ ወይም ይፍጩ።',
        en: 'Pound or grind the roasted beans.',
      ),
      Tx(am: 'ውሃውን በጀበና ያፍሉ።', en: 'Boil the water in a jebena.'),
      Tx(
        am: 'ቡናውን ጨምረው እንደገና ያፍሉና እንዲረጋ ይተዉት።',
        en: 'Add the coffee, bring it back to the boil, then let it settle.',
      ),
      Tx(
        am: 'በሶስት ዙር ያቅርቡ፦ አቦል፣ ቶና፣ በረካ።',
        en: 'Serve in three rounds: abol, tona and bereka.',
      ),
    ],
  ),
];
