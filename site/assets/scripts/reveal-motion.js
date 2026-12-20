import { animate } from '../vendor/anime.esm.min.js';

export class RevealMotion {
  static play() {
    const observer = new IntersectionObserver((entries) => {
      entries
        .filter((entry) => entry.isIntersecting || entry.boundingClientRect.top < 0)
        .forEach((entry, index) => {
          observer.unobserve(entry.target);
          const skipped = !entry.isIntersecting;
          animate(entry.target, {
            opacity: [0, 1],
            y: [28, 0],
            duration: skipped ? 1 : 800,
            ease: 'outCubic',
            delay: skipped ? 0 : index * 90,
          });
        });
    }, { rootMargin: '0px 0px -8% 0px' });
    document.querySelectorAll('[data-reveal]').forEach((element) => observer.observe(element));
  }
}
