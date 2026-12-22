import { useEffect, useRef, useState } from 'react';
import { LEVELS, TUTORIALS } from './tutorials.js';

export function Sidebar({ language, texts, done, current }) {
  const [open, setOpen] = useState(false);
  const active = useRef(null);
  useEffect(() => {
    setOpen(false);
    active.current?.scrollIntoView({ block: 'nearest' });
  }, [current]);

  return (
    <aside className="sidebar">
      <button type="button" className="btn btn-outline-secondary w-100 d-lg-none" aria-expanded={open}
        aria-controls="tutorial-list" onClick={() => setOpen(!open)}>{texts.list}</button>
      <nav id="tutorial-list" aria-label={texts.list} className={open ? '' : 'd-none d-lg-block'}>
        {LEVELS.map((level) => (
          <section key={level}>
            <h2 className="h6 mt-3">{texts.levels[level]}</h2>
            <ol className="list-unstyled mb-0">
              {TUTORIALS.filter((tutorial) => tutorial.level === level).map(({ id, number, title }) => (
                <li key={id}>
                  <a href={`#/${language}/${id}`} ref={id === current ? active : null}
                    aria-current={id === current ? 'page' : undefined}>
                    <span className="number">{done.includes(id) ? '✓' : number}</span>{title[language]}
                  </a>
                </li>
              ))}
            </ol>
          </section>
        ))}
      </nav>
    </aside>
  );
}
