# Bible Quiz – Wisdom and Knowledge

A free Bible quiz with **1,338 questions from all 66 books**. Every question has a hint and the Bible verse.

- **Play online:** [biblialivre.app.br/bible-quiz](https://www.biblialivre.app.br/bible-quiz/)
- **Free, no ads, no sign-up.**
- **Bible text:** the WEB, an English Bible in the public domain ([ebible.org](https://ebible.org/)). The verses are copied word for word.

## How it was made

The questions were first written in Portuguese for the [Quiz Bíblico](https://www.biblialivre.app.br/quiz-biblico/) (source code: [quiz-biblico-arc1911](https://github.com/RomuloCSR/quiz-biblico-arc1911)). They were translated into American English with the help of AI, checked against the English verses, and reviewed by a second AI model.

## Files

| Folder | What it holds |
|---|---|
Everything the project needs is in this repository; nothing is read from other folders.

| Folder | What it holds |
|---|---|
| **Data and text** | |
| [dados/perguntas-en](dados/perguntas-en) | the questions, one JSON file per book (01-GEN to 66-REV) |
| [fontes](fontes) | the sources the site generator reads: the WEB Bible text (public domain) and the list of the Portuguese quiz (ids, verse references, page names). See [fontes/LEIA-ME.md](fontes/LEIA-ME.md) |
| **App** | |
| [app](app) | the apps for Android, Windows and Linux, with the build and test tools. See [app/LEIA-ME.md](app/LEIA-ME.md) |
| **Site** | |
| [site/bible-quiz](site/bible-quiz) | the ready site (static HTML, CSS and JavaScript) |
| [scripts](scripts) | the site generator and the checks |
| [assets](assets) | styles, scripts and icons |

## Found a mistake?

Please tell us in the [Issues](https://github.com/RomuloCSR/bible-quiz/issues) tab. Write the book, the question and what is wrong.

## License

The code and the questions are under the [GNU GPL v3](LICENSE). The Bible verses come from a public-domain text.

## Other projects

- **Quiz Bíblico** (Portuguese): [site](https://www.biblialivre.app.br/quiz-biblico/)
- **Bíblia Traduzida** (Portuguese, public domain): [site](https://www.biblialivre.app.br/biblia-traduzida/), [GitHub](https://github.com/RomuloCSR/biblia-traduzida)
- **Bíblia Almeida ARC-1911** (Portuguese): [site](https://www.biblialivre.app.br/biblia-almeida-arc-1911/)

All for the honor and glory of God.
