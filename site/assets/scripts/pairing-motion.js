import { animate, stagger } from '../vendor/anime.esm.min.js';

export class PairingMotion {
  static play() {
    const boxes = document.querySelector('.code-boxes');
    if (!boxes) return;
    const typing = animate('.code-box', {
      opacity: [0.15, 1],
      y: [8, 0],
      duration: 420,
      ease: 'outBack',
      delay: stagger(130),
      loop: true,
      loopDelay: 2400,
      autoplay: false,
    });
    new IntersectionObserver(([entry]) => (entry.isIntersecting ? typing.play() : typing.pause()), { threshold: 0.6 }).observe(boxes);
  }
}
