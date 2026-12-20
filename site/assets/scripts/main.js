import { HeroMotion } from './hero-motion.js';
import { OutageDemoMotion } from './outage-demo-motion.js';
import { PairingMotion } from './pairing-motion.js';
import { RevealMotion } from './reveal-motion.js';

document.documentElement.dataset.motionReady = '1';

if (!matchMedia('(prefers-reduced-motion: reduce)').matches) {
  try {
    HeroMotion.play();
    RevealMotion.play();
    OutageDemoMotion.play();
    PairingMotion.play();
  } catch (error) {
    document.documentElement.classList.remove('motion');
    console.error(error);
  }
}
