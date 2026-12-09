/// OJO's puppet rig: the parts of the front-facing OJO, copied from the rig
/// manifest (`parts_manifest.json`, scale 0.36 of a 1254 px drawing).
///
/// Each part is a small picture in `assets/ojo/puppet/`. [PuppetPart.pivot] is
/// the point inside the part it turns around, and [PuppetPart.anchor] is where
/// that point sits on the 1254 px drawing. Moving a part means rotating it
/// around its pivot, so a joint never opens. Face parts sit on a face-coloured
/// patch, so they can be laid over the blank face.
library;

/// The scale from the 1254 px drawing to the parts' own pixels.
const puppetScale = 0.36;

/// The front view of OJO's figure, in the parts' own pixels (from the rest
/// pose: antenna tip to the feet, ear to ear across the headphones).
const puppetFigureLeft = 78.0, puppetFigureRight = 372.0;
const puppetFigureTop = 34.0, puppetFigureBottom = 415.0;

class PuppetPart {
  const PuppetPart(
    this.file,
    this.width,
    this.height,
    this.pivotX,
    this.pivotY,
    this.anchorX,
    this.anchorY,
  );

  final String file;

  /// Size in the parts' own pixels.
  final double width, height;

  /// The rotation point inside the part, in the parts' own pixels.
  final double pivotX, pivotY;

  /// Where the pivot sits on the 1254 px drawing.
  final double anchorX, anchorY;

  String get asset => 'assets/ojo/puppet/$file';
}

const puppetAntenna = PuppetPart(
  'antenna.webp',
  54,
  80,
  27.0,
  76.32,
  625.0,
  310.0,
);

const puppetHeadBlank = PuppetPart(
  'head_blank.webp',
  292,
  219,
  145.8,
  206.28,
  625.0,
  805.0,
);

const puppetTorso = PuppetPart(
  'torso.webp',
  147,
  109,
  73.8,
  60.48,
  625.0,
  955.0,
);

const puppetArmLeft = PuppetPart(
  'arm_left.webp',
  63,
  55,
  48.24,
  15.12,
  490.0,
  864.0,
);

const puppetArmRight = PuppetPart(
  'arm_right.webp',
  62,
  53,
  14.04,
  15.12,
  760.0,
  864.0,
);

const puppetLegLeft = PuppetPart(
  'leg_left.webp',
  73,
  48,
  35.28,
  9.36,
  528.0,
  1045.0,
);

const puppetLegRight = PuppetPart(
  'leg_right.webp',
  70,
  48,
  37.44,
  9.36,
  722.0,
  1045.0,
);

const puppetEyeOpenL = PuppetPart(
  'eye_open_l.webp',
  45,
  48,
  22.5,
  24.0,
  489.0,
  610.0,
);

const puppetEyeOpenR = PuppetPart(
  'eye_open_r.webp',
  45,
  48,
  22.5,
  24.0,
  761.0,
  610.0,
);

const puppetEyeClosedL = PuppetPart(
  'eye_closed_l.webp',
  54,
  22,
  27.0,
  11.0,
  489.0,
  610.0,
);

const puppetEyeClosedR = PuppetPart(
  'eye_closed_r.webp',
  52,
  22,
  26.0,
  11.0,
  761.0,
  610.0,
);

const puppetEyeHappyL = PuppetPart(
  'eye_happy_l.webp',
  57,
  27,
  28.5,
  13.5,
  489.0,
  600.0,
);

const puppetEyeHappyR = PuppetPart(
  'eye_happy_r.webp',
  54,
  24,
  27.0,
  12.0,
  761.0,
  600.0,
);

const puppetEyeSleepyL = PuppetPart(
  'eye_sleepy_l.webp',
  50,
  22,
  25.0,
  11.0,
  489.0,
  610.0,
);

const puppetEyeSleepyR = PuppetPart(
  'eye_sleepy_r.webp',
  50,
  22,
  25.0,
  11.0,
  761.0,
  610.0,
);

const puppetMouthW = PuppetPart('mouth_w.webp', 25, 9, 12.5, 4.5, 625.0, 646.0);

const puppetMouthHappy = PuppetPart(
  'mouth_happy.webp',
  28,
  24,
  14.0,
  12.0,
  625.0,
  650.0,
);

const puppetMouthTalk = PuppetPart(
  'mouth_talk.webp',
  28,
  28,
  14.0,
  14.0,
  625.0,
  652.0,
);

const puppetMouthO = PuppetPart('mouth_o.webp', 8, 9, 4.0, 4.5, 625.0, 652.0);

// Extra faces (faces_manifest.json): sad, grumpy and their pout.
const puppetEyeSadL = PuppetPart(
  'eye_sad_l.webp',
  46,
  60,
  23.0,
  35.21,
  489.0,
  610.0,
);

const puppetEyeSadR = PuppetPart(
  'eye_sad_r.webp',
  46,
  60,
  23.0,
  35.21,
  761.0,
  610.0,
);

const puppetEyeGrumpyL = PuppetPart(
  'eye_grumpy_l.webp',
  46,
  36,
  23.09,
  12.36,
  489.0,
  610.0,
);

const puppetEyeGrumpyR = PuppetPart(
  'eye_grumpy_r.webp',
  46,
  36,
  22.91,
  12.36,
  761.0,
  610.0,
);

const puppetMouthPout = PuppetPart(
  'mouth_pout.webp',
  25,
  12,
  12.5,
  6.0,
  625.0,
  646.0,
);

/// Every part, for bundling checks and preloading.
const puppetParts = [
  puppetAntenna,
  puppetHeadBlank,
  puppetTorso,
  puppetArmLeft,
  puppetArmRight,
  puppetLegLeft,
  puppetLegRight,
  puppetEyeOpenL,
  puppetEyeOpenR,
  puppetEyeClosedL,
  puppetEyeClosedR,
  puppetEyeHappyL,
  puppetEyeHappyR,
  puppetEyeSleepyL,
  puppetEyeSleepyR,
  puppetMouthW,
  puppetMouthHappy,
  puppetMouthTalk,
  puppetMouthO,
  puppetEyeSadL,
  puppetEyeSadR,
  puppetEyeGrumpyL,
  puppetEyeGrumpyR,
  puppetMouthPout,
];

// --- props ----------------------------------------------------------------

/// Something OJO can hold up in front of his chest (see `OjoPuppet.prop`).
enum PuppetProp { cup, phone }

/// A prop's picture in `assets/ojo/puppet/props/`, in the parts' own pixels
/// (the same 0.36 scale of the 1254 px drawing as the parts). [gripX], [gripY]
/// is the point of the picture OJO's paw closes on.
class PuppetPropArt {
  const PuppetPropArt(
    this.file,
    this.width,
    this.height,
    this.gripX,
    this.gripY,
  );

  final String file;
  final double width, height, gripX, gripY;

  String get asset => 'assets/ojo/puppet/props/$file';
}

/// The props' pictures, copied from `props/props_manifest.json` (scale 0.36,
/// `gripLocal` is the grip). A prop whose picture is not bundled is simply not
/// drawn (and OJO keeps his arm down), see `OjoPuppet`.
const puppetPropArt = <PuppetProp, PuppetPropArt>{
  PuppetProp.cup: PuppetPropArt('cup.webp', 51, 70, 24.48, 43.4),
  PuppetProp.phone: PuppetPropArt('phone.webp', 46, 72, 22.08, 43.2),
};

/// The middle of the right paw in [puppetArmRight]'s own pixels (where a prop
/// is gripped).
const puppetPawRight = (x: 44.0, y: 30.0);
