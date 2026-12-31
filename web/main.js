import { bootGame } from './shell.js';

const STORAGE_KEY = 'fibrin.save.v1';

const SHOT_IDS = {
  title: 1,
  combat: 2,
  floor2: 3,
  boss_finale: 4,
  boss: 4,
  shop: 5,
  bestiary: 6,
  summary: 7,
  settings: 8,
};

const TEXTURES = [
  { id: 1, url: 'textures/actors.png' },
  { id: 2, url: 'textures/actors_normal.png' },
  { id: 3, url: 'textures/weapons_props.png' },
  { id: 4, url: 'textures/weapons_props_normal.png' },
  { id: 5, url: 'textures/tiles_env.png' },
  { id: 6, url: 'textures/tiles_env_normal.png' },
  { id: 7, url: 'textures/vfx_ui.png' },
];

const AUDIO_CUES = [
  null,
  'audio/blunderbuss.wav',
  'audio/siphon.wav',
  'audio/cork_tommy.wav',
  'audio/mallet_swing.wav',
  'audio/mallet_reflect.wav',
  'audio/roll_whoosh.wav',
  'audio/shell_clink.wav',
  'audio/pop_hit.wav',
  'audio/crate_smash.wav',
  'audio/keg_boom.wav',
  'audio/coin_chime.wav',
  'audio/heart_pickup.wav',
  'audio/door_slam.wav',
  'audio/scourge_laugh.wav',
  'audio/boss_slam.wav',
  'audio/hurt_boing.wav',
  'audio/soundtrack.mp3',
  'audio/syringe_ping.wav',
  'audio/bugle_horn.wav',
];

function loadSaved(blood, statePtr) {
  const raw = localStorage.getItem(STORAGE_KEY);
  if (!raw) return;
  const saved = JSON.parse(raw);
  if (!saved || typeof saved !== 'object' || Array.isArray(saved)) return;
  const musicVol = typeof saved.musicVol === 'number' && Number.isFinite(saved.musicVol) ? saved.musicVol : 0.72;
  const sfxVol = typeof saved.sfxVol === 'number' && Number.isFinite(saved.sfxVol) ? saved.sfxVol : 0.85;
  const shake = typeof saved.shake === 'boolean' ? (saved.shake ? 1 : 0) : 1;
  const grain = typeof saved.grain === 'boolean' ? (saved.grain ? 1 : 0) : 1;
  const rawBest = typeof saved.bestScore === 'number' && Number.isFinite(saved.bestScore) ? Math.trunc(saved.bestScore) : 0;
  const bestScore = Math.max(0, Math.min(2147483647, rawBest));
  blood.fibrin_load_save?.(statePtr, musicVol, sfxVol, shake, grain, bestScore);
}

function saveState(blood, statePtr) {
  const payload = {
    musicVol: blood.fibrin_get_music_vol?.(statePtr) ?? 0.72,
    sfxVol: blood.fibrin_get_sfx_vol?.(statePtr) ?? 0.85,
    shake: Boolean(blood.fibrin_get_shake?.(statePtr) ?? 1),
    grain: Boolean(blood.fibrin_get_grain?.(statePtr) ?? 1),
    bestScore: blood.fibrin_get_best_score?.(statePtr) ?? 0,
  };
  localStorage.setItem(STORAGE_KEY, JSON.stringify(payload));
  blood.fibrin_clear_save_dirty?.(statePtr);
}

let lastMuted = null;

bootGame({
  wasmUrl: 'fibrin.wasm',
  ffiPrefix: 'fibrin',
  mode2d: true,
  fontUrl: 'textures/font-sdf.png',
  textures: TEXTURES,
  audioCues: AUDIO_CUES,
  audioOptions: { masterGain: 0.82, debounceMs: 18 },
  persistence: {
    load: loadSaved,
    isDirty: (blood, statePtr) => Boolean(blood.fibrin_is_save_dirty?.(statePtr)),
    save: saveState,
  },
  onInit: ({ blood, statePtr }) => {
    const params = new URLSearchParams(window.location.search);
    const shot = params.get('shot');
    if (shot && SHOT_IDS[shot]) {
      blood.fibrin_set_shot?.(statePtr, SHOT_IDS[shot]);
    }
  },
  onFrame: ({ blood, statePtr, audio }) => {
    const muted = Boolean(blood.fibrin_is_muted?.(statePtr));
    if (muted !== lastMuted) {
      lastMuted = muted;
      audio?.setMuted?.(muted);
    }
  },
  debugHooks: ({ blood, statePtr }) => ({
    setShot(name) {
      const id = typeof name === 'number' ? name : (SHOT_IDS[name] || 0);
      blood.fibrin_set_shot?.(statePtr, id);
    },
    getState() {
      return {
        floor: blood.fibrin_get_floor?.(statePtr) ?? 1,
        scourge: blood.fibrin_get_scourge?.(statePtr) ?? 0,
        score: blood.fibrin_get_score?.(statePtr) ?? 0,
        mode: blood.fibrin_get_mode?.(statePtr) ?? 0,
        room: blood.fibrin_get_room?.(statePtr) ?? 0,
        hearts: blood.fibrin_get_hearts?.(statePtr) ?? 0,
        bestScore: blood.fibrin_get_best_score?.(statePtr) ?? 0,
        muted: Boolean(blood.fibrin_is_muted?.(statePtr)),
      };
    },
  }),
});
