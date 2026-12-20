import { animate, createTimeline, stagger } from '../vendor/anime.esm.min.js';

export class HeroMotion {
  static play() {
    createTimeline({ defaults: { ease: 'outExpo', duration: 1000 } })
      .add('.hero h1, .hero .lead, .hero .cta, .hero .meta', { opacity: [0, 1], y: [28, 0] }, stagger(120))
      .add('.phone', { opacity: [0, 1], y: [48, 0], scale: [0.94, 1] }, 150);

    const loops = [
      animate('.phone-stage', { y: [0, -12], duration: 3200, ease: 'inOutSine', alternate: true, loop: true }),
      animate('.phone-stage .ring', {
        scale: [0.7, 1.35],
        opacity: [0.55, 0],
        duration: 3600,
        ease: 'outQuad',
        delay: stagger(1200),
        loop: true,
      }),
    ];

    new IntersectionObserver(([entry]) => {
      for (const loop of loops) entry.isIntersecting ? loop.play() : loop.pause();
    }).observe(document.querySelector('.phone-stage'));
  }
}
