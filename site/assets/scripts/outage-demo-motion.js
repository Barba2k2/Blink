import { createTimeline } from '../vendor/anime.esm.min.js';

export class OutageDemoMotion {
  static play() {
    const root = document.querySelector('[data-detect]');
    if (!root) return;
    const dots = root.querySelectorAll('.dot');
    const notes = root.querySelectorAll('[data-note]');
    const timeline = createTimeline({ autoplay: false, loop: true, loopDelay: 1600, defaults: { ease: 'outQuad' } });
    dots.forEach((dot, index) => {
      const at = index * 520;
      const failed = dot.dataset.state === 'fail';
      timeline.add(dot, { backgroundColor: failed ? '#ff453a' : '#30d158', scale: [1, 1.4, 1], duration: 380 }, at);
      timeline.add(notes, { opacity: (note) => (Number(note.dataset.note) === Number(dot.dataset.step) ? 1 : 0.55), duration: 260 }, at);
    });
    timeline.add(dots, { backgroundColor: '#3a3d46', duration: 400 }, '+=1400');
    new IntersectionObserver(([entry]) => (entry.isIntersecting ? timeline.play() : timeline.pause()), { threshold: 0.4 }).observe(root);
  }
}
