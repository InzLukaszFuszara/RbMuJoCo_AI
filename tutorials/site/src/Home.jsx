import { LEVELS, TUTORIALS } from './tutorials.js';

function Entry({ tutorial, language, done }) {
  return (
    <li className="col">
      <a className="entry" href={`#/${language}/${tutorial.id}`} data-tutorial={tutorial.id}>
        <span className="entry-number">{done ? '✓' : tutorial.number}</span>
        <span className="entry-text">
          <strong>{tutorial.title[language]}</strong>
          <span className="text-body-secondary">{tutorial.goal[language]}</span>
        </span>
        {tutorial.preview && <img src={tutorial.preview} alt="" loading="lazy" width="96" height="72" />}
      </a>
    </li>
  );
}

export function Home({ language, texts, done }) {
  const next = TUTORIALS.find(({ id }) => !done.includes(id)) ?? TUTORIALS[0];
  return (
    <main className="container-xl py-5">
      <h1 className="display-5 fw-bold">{texts.brand}</h1>
      <p className="lead reading">{texts.lead}</p>
      <p className="d-flex flex-wrap align-items-center gap-3">
        <a className="btn btn-primary btn-lg" href={`#/${language}/${next.id}`}>
          {done.length ? `${texts.continue}: ${next.title[language]}` : texts.start}
        </a>
        <span className="text-body-secondary">{texts.progress(done.length, TUTORIALS.length)}</span>
      </p>
      {LEVELS.map((level) => (
        <section key={level} className="mt-5" data-level={level}>
          <h2>{texts.levels[level]}</h2>
          <p className="reading text-body-secondary">{texts.levelLeads[level]}</p>
          <ol className="row row-cols-1 row-cols-lg-2 g-3 list-unstyled">
            {TUTORIALS.filter((tutorial) => tutorial.level === level).map((tutorial) => (
              <Entry key={tutorial.id} tutorial={tutorial} language={language} done={done.includes(tutorial.id)} />
            ))}
          </ol>
        </section>
      ))}
    </main>
  );
}
