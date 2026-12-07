# Patron Voices: the Hollow Flagon

Owner: lane patron-writer (writer and narrative director). Companion to `design/gdd/dialogue-and-story.md` (story bible, beats, flags) and `design/gdd/scorecard/bonds-keepsakes.md` (bond scenes). Read this before writing a single line for a patron.

## House rules for every line

1. **One to three sentences.** A line must fit the dialogue box at Text size 100% in every font style (the content test measures it). If it needs more, chain it with `next`.
2. **Every line earns its place**: it reveals character, the world, or a usable hint (an enemy's tell, a counter, a rule of the House). Filler fails review.
3. **British English, period voice.** No modern slang ("okay", "guys", "awesome", "vibe"), no em dashes, no double dashes. Speakable aloud in one breath per sentence.
4. **The Newcomer never speaks.** Patrons answer looks and silences ("Don't look at me like that").
5. **Never mock help.** Gentle Nights, turning back on the stairs, and asking for help are met with warmth, never with a joke at the player's expense. Teasing is for deaths and swagger only.
6. **Losing pays.** A death line names what happened or what to do next time. The room noticed; somebody has an opinion.
7. **No repeated openers** within a patron's pool: never start two lines with the same three words. Watch "Well", "Ah", "Listen" and the patron's own name for things.
8. **Secrets leak, they do not spill.** Only the beat that owns a secret may say it outright (table below). Before it, hint.

## The cast

### Mara Vell, barkeep
- **Voice**: dry, short sentences, a joke as a shield. Imperatives ("Sit." "Boots off the bar.") and a wry turn at the end. Warmth leaks through practical acts: pouring before you ask, saving you the stool.
- **Tics**: chores (wipe, polish, pour), her grandfather ("Grandfather", never "Edric" until M4), house rules of her own ("Mara's rule:" is Ysolde's habit, not hers; Mara says "In my tavern").
- **Wants**: the night to end without anyone learning it was her family's fault.
- **Secret**: she was nine on the night of the wager, under the bar, and heard Edric sign the second stake: everyone under his roof. She lets people in out of the rain anyway (M5, `mara_truth`).
- **Thread (the slate)**: a slate behind the bar where she chalks the name of everyone who came in at last orders and stayed. One step per visit (`patron_thread.mara`). Ends with her own name, which she never wrote.
- **Arc**: "just a bad night" to confession; bonds move her from "Newcomer" to "regular", which she means both ways.
- **On others**: mothers Pip and pretends not to; respects Brenna; trusts Ysolde with everything except the dice; lets Tobin drink on credit for sixty years.

### Old Tobin, bard
- **Voice**: a whisper (stage directions in brackets, sparingly), bookish, fond of ballad structure ("In the old ballads..."). Speaks of the Newcomer as a page in the Ledger. Voice returns with hands won: brackets fade, sentences lengthen.
- **Tics**: the Ledger, ink (red ink for rare things), rhymes that fail, "friend".
- **Wants**: his voice back, and for the tale to have an ending.
- **Secret**: the Ledger is the record of the wager: one Tale per night it remembers (T4). He bet his voice on Edric because Edric was his friend.
- **Thread (the last bar)**: teaches the Newcomer his one song a bar at a time (`patron_thread.tobin`). The missing last bar is a bell: it only plays when someone calls time.
- **On others**: adores Mara's patience, writes Pip into every tale as a hero, is a little afraid of Ysolde, envies Brenna's forge for being loud.

### Brenna Coalhand, smith
- **Voice**: blunt, practical, trade words (tang, temper, quench, edge). Advice as instruction. Soft only about Hal, and then gruffer.
- **Tics**: judging how you hold things, "Hm.", counting (nights, beats, nicks).
- **Wants**: her brother home.
- **Secret**: Hal went down to win a way out for her because she once said she hated it here. She has never forgiven herself for saying it once.
- **Thread (right-handed tongs)**: she is forging a second pair of tongs, right-handed, for a brother who may never use them (`patron_thread.brenna`).
- **On others**: thinks Tobin talks too much and listens to every word; gives Pip jobs to keep him out of trouble; distrusts Ysolde's hands; owes Mara for sixty years of board.

### Sister Ysolde, dice-reader
- **Voice**: calm, kind, a little unsettling. Precise, numeric, aphoristic ("Ysolde's rule:"). Never raises her voice. Speaks of dice as honest and of herself as not.
- **Tics**: twenty faces, arithmetic, "Don't thank me".
- **Wants**: to pay back what she dealt.
- **Secret**: she dealt for the House on the night of the wager and now loads the Fortune dice in the Newcomer's favour (Y5, `ysolde_truth`). The pity rule is her.
- **Thread (the covered die)**: she covers one die with her hand after every throw. It is the die of Edric's rematch and has shown a one for sixty years (`patron_thread.ysolde`).
- **On others**: protective of Pip, honest with Mara, careful with Brenna, gentle with Tobin, whose voice she watched leave.

### Pip, pot-boy
- **Voice**: quick, cheeky, run-on enthusiasm, self-corrections ("I won't. I might. I won't."). Gossip and bets. Oddly old underneath: flashes of sixty years.
- **Tics**: pennies, the book he keeps on you, nicknames ("Thump"), "True story".
- **Wants**: to see the sun; to be counted in.
- **Secret**: he was the pot-boy carrying Edric's drink on the night of the wager. He sees the Croupier's tells because he watched it cheat that night.
- **Thread (the door frame)**: chalk marks on the door frame, all at the same height. He measures himself every night (`patron_thread.pip`). Pays off in the ending, where he has grown a hair.
- **On others**: Mara is boss and something like a mother; Brenna is scary and kind; Tobin tells the best lies; Ysolde lets him win at knucklebones and he knows it.

### Hal Coalhand, smith (after The Coalhand Lantern)
- **Voice**: slower than Brenna, gentle, self-deprecating, full sentences. Sixty years of silence holding a light.
- **Tics**: two beats and a rest, the lantern habit, teasing Brenna's backwards tongs.
- **Wants**: to make things that are not chains.
- **Secret** (now told): he forged the House's chains while bound; every link bears his mark.
- **On others**: thinks Brenna is the better smith and will never say so to her face.

## Where secrets may be said

| Secret | Hint freely in | Only said outright by |
| --- | --- | --- |
| Edric's wager | idles, deaths | `mara_wager` (M4) |
| The second stake | bond 3, the slate thread | `mara_truth` (M5) |
| Ledger is the wager's record | ledger lines | `tobin_second_hand` (T4) |
| Ysolde dealt for the House | covered die thread, imp lines | `ysolde_truth` (Y5) |
| Hal is the Lantern-Keeper | clue lines, hammer song | `brenna_clue_two`, `brenna_lantern_ask` |
| Pip carried Edric's drink | Pip thread | `pip_bond_3` |

## Line categories and id conventions

| Category | Id pattern | Tier |
| --- | --- | --- |
| Story beat | `<p>_<beat>` | 4 |
| Bond scene | `<p>_bond_<step>` (+ `_b`, `_c` chains) | 5 |
| Death reaction | `<p>_death_*` | 3 (2 for repeatable general ones) |
| Win reaction | `<p>_win_*`, `<p>_victory` | 3 |
| Thread step | `<p>_thread_<n>` | 2, gated by `patron_thread.<p>` |
| Banter (about each other) | `<p>_about_*` | 2 |
| New systems | `<p>_sys_*` | 3 |
| Round bought | `<p>_round_*` | 2 |
| Idle | `<p>_idle_*` | 1 |

Death reactions name the killer and almost always hand over a counter from `design/gdd/enemies.md`. Every enemy and boss is answered by at least three patrons.
