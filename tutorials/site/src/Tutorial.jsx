import { marked } from 'marked';
import { useState } from 'react';
import { Code, Output } from './Code.jsx';
import { TUTORIALS } from './tutorials.js';

const RUN = 'ruby main.rb\n';

const Prose = ({ text }) => <div className="prose" dangerouslySetInnerHTML={{ __html: marked.parse(text) }} />;

function Step({ step, number, language, texts }) {
  return (
    <section className="step" aria-label={`${texts.step} ${number}`}>
      <span className="step-number" aria-hidden="true">{number}</span>
      <Prose text={step[language]} />
      {step.shell && <Code code={step.shell} texts={texts} kind="shell" />}
      {step.code && <Code code={step.code} file={step.file} note={step.continued && texts.continued} texts={texts} kind="file" />}
    </section>
  );
}

function Exercise({ exercise, language, texts }) {
  const [open, setOpen] = useState(false);
  return (
    <section className="exercise" data-exercise>
      <h2 className="h4">{texts.exercise}</h2>
      <Prose text={exercise[language]} />
      <button type="button" className="btn btn-outline-primary" aria-expanded={open} onClick={() => setOpen(!open)}>
        {open ? texts.hide : texts.show}
      </button>
      {open && (
        <div className="mt-3" data-solution>
          <p className="mb-2">{texts.replace} <code>{exercise.file}</code>:</p>
          <Code code={exercise.from} file={exercise.file} texts={texts} kind="from" />
          <p className="mb-2">{texts.with}:</p>
          <Code code={exercise.to} file={exercise.file} texts={texts} kind="to" />
          <Output text={exercise.output} texts={texts} kind="exercise-output" />
        </div>
      )}
    </section>
  );
}

const linkTo = (content) => `data:text/plain;charset=utf-8,${encodeURIComponent(content)}`;

export function Tutorial({ tutorial, language, texts, done, onToggle }) {
  const position = TUTORIALS.indexOf(tutorial);
  const [previous, next] = [TUTORIALS[position - 1], TUTORIALS[position + 1]];
  return (
    <article data-tutorial={tutorial.id}>
      <p className="text-primary fw-semibold mb-1">{texts.levels[tutorial.level]}, {tutorial.number}</p>
      <h1>{tutorial.title[language]}</h1>
      <p className="lead">{tutorial.goal[language]}</p>
      {tutorial.preview && (
        <figure className="picture">
          <img src={tutorial.preview} alt={texts.scene} width="720" height="405" />
          <figcaption>{texts.scene}</figcaption>
        </figure>
      )}
      {tutorial.steps.map((step, index) => (
        <Step key={index} step={step} number={index + 1} language={language} texts={texts} />
      ))}
      <section className="step">
        <span className="step-number" aria-hidden="true">{tutorial.steps.length + 1}</span>
        <h2 className="h4">{texts.run}</h2>
        <p>{texts.runLead}</p>
        <Code code={RUN} texts={texts} kind="run" />
        <Output text={tutorial.output} texts={texts} kind="output" />
        {tutorial.result && (
          <figure className="picture" data-result={tutorial.image}>
            <img src={tutorial.result} alt={texts.image(tutorial.image)} />
            <figcaption>{texts.image(tutorial.image)}</figcaption>
          </figure>
        )}
        {tutorial.after && <Prose text={tutorial.after[language]} />}
      </section>
      <Exercise exercise={tutorial.exercise} language={language} texts={texts} />
      <section className="my-4">
        <h2 className="h4">{texts.files}</h2>
        <ul className="list-inline">
          {Object.entries(tutorial.files).map(([name, content]) => (
            <li key={name} className="list-inline-item">
              <a className="btn btn-outline-secondary btn-sm" download={name} href={linkTo(content)}>{texts.download} {name}</a>
            </li>
          ))}
        </ul>
      </section>
      <div className="form-check fs-5">
        <input id="done" type="checkbox" className="form-check-input" checked={done.includes(tutorial.id)} onChange={onToggle} />
        <label htmlFor="done" className="form-check-label">{texts.done}</label>
      </div>
      <nav className="pager">
        {previous && <a href={`#/${language}/${previous.id}`}><small>{texts.previous}</small>{previous.title[language]}</a>}
        {next && <a className="ms-auto text-end" href={`#/${language}/${next.id}`}><small>{texts.next}</small>{next.title[language]}</a>}
      </nav>
    </article>
  );
}
