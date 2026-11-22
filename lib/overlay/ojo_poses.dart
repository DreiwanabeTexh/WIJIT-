/// OJO's poses (provisional, Dev 2 confirms the final list from the state machine). One picture per
/// pose lives in `assets/ojo/ojo_<pose>.png`; Assets 2 replaces the files under the same names.
/// A test checks this list matches the files, so adding a picture means adding it here too.
const ojoPoses = ['idle', 'peek', 'talk', 'happy', 'sleepy', 'shh'];

/// OJO at rest (the home screen header).
const restingPose = 'idle';

/// OJO peeking in with a nudge (the default pose of a bubble).
const nudgePose = 'peek';

/// The asset path of a pose picture.
String assetForPose(String pose) => 'assets/ojo/ojo_$pose.png';
