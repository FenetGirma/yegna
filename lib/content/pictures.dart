/// Shape (width ÷ height) of story pictures that aren't drawn for the
/// usual frame. Kids pages show these whole, at their own shape, so nobody
/// in them is cut off. Pictures not listed use the page's usual frame.
const pictureAspects = <String, double>{
  // Meron, page 1: the team's three-panel page, cut into its panels so
  // each shows big with its own line.
  'assets/images/meron_rope_1.jpg': 543 / 642,
  'assets/images/meron_rope_2.jpg': 593 / 642,
  'assets/images/meron_rope_3.jpg': 1156 / 679,
  'assets/images/meron_hug.jpg': 1226 / 1283,
  'assets/images/meron_trusted.jpg': 1223 / 1280,
  'assets/images/meron_gate.jpg': 952 / 1269,
  'assets/images/meron_bed.jpg': 1086 / 1448,
  'assets/images/meron_buna.jpg': 1086 / 1448,
  // The three choices (square tiles).
  'assets/images/meron_choice_hush.jpg': 1,
  'assets/images/meron_choice_tell.jpg': 1,
  'assets/images/meron_choice_no.jpg': 1,
};

/// Where each speaker stands in a picture, across its width (0 left, 1
/// right): a Kids speech bubble's tail points up at them. Speakers not
/// listed get the tail near the left.
const pictureSpeakers = <String, Map<String, double>>{
  'assets/images/meron_rope_3.jpg': {'meron': 0.28},
  'assets/images/meron_hug.jpg': {'meron': 0.32, 'mum': 0.66},
  'assets/images/meron_gate.jpg': {'meron': 0.3, 'neighbour': 0.72},
  'assets/images/meron_bed.jpg': {'meron': 0.5},
  'assets/images/meron_buna.jpg': {'meron': 0.3, 'mum': 0.6},
};

/// Kids activity pages ("Which words…?", "How did … feel?") show their
/// picture as a wide strip above the activity. For a tall picture, where
/// the strip sits: -1 is the top of the picture, 1 the bottom.
const pictureStripFocus = <String, double>{
  // Meron's face and the sweet in her hand, from the top of her hair.
  'assets/images/meron_bed.jpg': -0.17,
};
