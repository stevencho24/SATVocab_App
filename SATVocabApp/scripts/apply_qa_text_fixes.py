#!/usr/bin/env python3
"""Apply QA_TEXT_REVISIONS.md fixes to Day*_exercises.json. Idempotent where possible."""

from __future__ import annotations

import json
from pathlib import Path

ED = Path(__file__).resolve().parent.parent / "ExerciseData"
# When run from repo root scripts folder adjust; we'll set ED absolute below.
ED = Path("/Users/stevencho/SATVocabApp/SATVocabApp/ExerciseData")

# (day, word_lower) -> list of (old_substring_or_exact_question, new_question)
# Matching: if old appears in question (or equals), replace whole question with new.
# Prefer unique old substrings.

FIXES: dict[tuple[int, str], list[tuple[str, str]]] = {}


def fx(day: int, word: str, old: str, new: str) -> None:
    FIXES.setdefault((day, word.lower()), []).append((old, new))


# ── Week 4 ──────────────────────────────────────────────────────────────────
fx(24, "prompt",
   "The leak ______ a crisis meeting that lasted until dawn.",
   "The leak was enough to ______ a crisis meeting that lasted until dawn.")
fx(25, "implement",
   "The treaty was signed but never ______, so borders stayed tense.",
   "The treaty was signed but officials never managed to ______ it, so borders stayed tense.")
fx(27, "exasperate",
   "The puppy's chewing ______ her until training finally stuck.",
   "The puppy's chewing continued to ______ her until training finally stuck.")
fx(27, "prompt",
   "Guilt ______ him to confess though lawyers advised silence.",
   "Guilt was enough to ______ him to confess though lawyers advised silence.")
fx(28, "allege",
   "Victims ______ abuse for years before an investigation opened.",
   "Victims continued to ______ abuse for years before an investigation opened.")

# ── Week 5 ──────────────────────────────────────────────────────────────────
fx(33, "transcend",
   "The producer bragged that the album's lead single _____ genre labels, borrowing equally from jazz harmony, Appalachian folk, and Berlin electronica.",
   "The producer bragged that the album's lead single seemed to _____ genre labels, borrowing equally from jazz harmony, Appalachian folk, and Berlin electronica.")
fx(34, "exasperate",
   "Slow internet _____ remote workers during every video call.",
   "Slow internet continued to _____ remote workers during every video call.")
fx(34, "manifest",
   "Talent _____ early in athletes who outrun coaches' expectations.",
   "Talent tends to _____ early in athletes who outrun coaches' expectations.")
fx(34, "sybarite",
   "The memoir mocked Silicon Valley _____ who bragged about artisanal water.",
   "The memoir mocked the Silicon Valley _____ who bragged about artisanal water.")
fx(34, "debilitate",
   "Heat and thirst _____ the hikers before the rescue chopper arrived.",
   "Heat and thirst continued to _____ the hikers before the rescue chopper arrived.")

# ── Week 6 ──────────────────────────────────────────────────────────────────
fx(37, "chastise",
   "she publicly _____ him in the meeting",
   "She didn’t just correct the mistake—she chose to publicly _____ him in the meeting, which made everyone uncomfortable.")
fx(38, "mimic",
   "Some students _____ the teacher’s gestures, thinking it was funny until they saw her expression.",
   "Some students began to _____ the teacher’s gestures, thinking it was funny until they saw her expression.")
fx(41, "wane",
   "it slowly _____ as costs became clearer.",
   "Support for the proposal didn’t vanish overnight; it began to slowly _____ as costs became clearer.")

# ── Week 7 ──────────────────────────────────────────────────────────────────
fx(43, "decry",
   "saying the new rules favored tourists over locals.",
   "Residents _____ the noise ordinance changes, saying the new rules favor tourists over locals.")

# ── Week 8 ──────────────────────────────────────────────────────────────────
fx(56, "supplant",
   "Streaming services quickly _____d DVDs for most households.",
   "Streaming services quickly began to _____ DVDs for most households.")

# ── Week 12 ─────────────────────────────────────────────────────────────────
fx(84, "disavow",
   "The scientific community _____ d the findings after replication attempts failed",
   "The scientific community chose to _____ the findings after replication attempts failed — not by questioning the original researchers' honesty but by following the standard process by which a finding that cannot be reproduced is removed from the body of established knowledge.")

# ── Week 13 ─────────────────────────────────────────────────────────────────
fx(85, "incense",
   "more than it incensed her",
   "The decision to omit her name from the acknowledgments managed to _____ her colleagues on her behalf more than it upset her — she had expected it, and the expectation had removed the possibility of surprise that is necessary for genuine outrage.")
fx(86, "assimilate",
   "worked hard to _____ local customs",
   "The immigrant family worked hard to _____ to local customs — learning the language, attending community events, and adjusting their schedules — while preserving their own traditions at home.")

# ── Week 14 ─────────────────────────────────────────────────────────────────
fx(95, "eradicate",
   "succeeded in _____ ing the disease",
   "The program had succeeded in its effort to _____ the disease from two of the three regions where it had been endemic — a success that created pressure to extend the campaign and a temptation to declare victory before the third region had been addressed.")
fx(95, "deride",
   "_____ ing a position rather than engaging it",
   "The essay argues that to _____ a position rather than engaging it is a reliable signal that the person doing so cannot engage it — that contempt is a substitute for argument that tends to appear when the argument is unavailable.")
fx(96, "diminutive",
   "examines _____ ives in language",
   "The essay examines _____ forms in language — the suffixes and constructions that signal small scale — and notes that they consistently carry connotations of affection, condescension, or diminishment that the base word doesn't, depending on the relationship between speaker and subject.")
fx(97, "misanthrope",
   "that _____ y is a disappointed form",
   "The essay argues that the attitude of a _____ is a disappointed form of idealism — that the people most hostile to humanity are often those who had expected the most from it and whose hostility is proportional to the gap between expectation and experience.")
fx(98, "aggrandize",
   "career _____ izing the field's achievements",
   "She had spent her career working to _____ the field's achievements rather than her own, which had produced an institution with a strong reputation and a founder who was not the person the institution reminded people of.")

# ── Week 15 ─────────────────────────────────────────────────────────────────
fx(99, "reciprocate",
   "The chemical reaction is _____ ing",
   "In the chemical reaction, the compounds _____ — each acting on the other simultaneously — which makes modeling it more complex than a linear cause-and-effect relationship would require.")
fx(102, "disseminate",
   "She had been _____ ing the same incorrect data point",
   "She had continued to _____ the same incorrect data point for years, citing a source that had itself cited a source that had made an error in transcription — a chain of trusted reproduction that had moved the error past any reasonable encounter with the original.")
fx(104, "deplete",
   "A _____ ed immune system",
   "An immune system that disease and stress _____ doesn't fail dramatically — it fails gradually, the small infections that a healthy system resolves without intervention now requiring treatment, the margin between function and failure narrowed until there isn't one.")

# ── Week 16 ─────────────────────────────────────────────────────────────────
fx(107, "anticipate",
   "quality of this _____ ation is the primary",
   "The essay examines how institutions _____ the needs of populations they serve and argues that the quality of this foresight is the primary determinant of institutional effectiveness — since systems designed for the modal case routinely fail the cases that differ from it.")
fx(110, "appease",
   "the _____ ment strategy in historical diplomacy",
   "The essay examines the strategy of trying to _____ an adversary in historical diplomacy and asks when it failed — concluding that it failed not because accommodating an adversary is never rational but because the specific adversary being engaged had interests that no concession could satisfy.")
fx(110, "collaborate",
   "what makes _____ ation difficult in academic contexts",
   "The essay examines what makes it difficult to _____ in academic contexts — the incentive structures that reward individual contribution, the intellectual ownership questions that shared work complicates — and asks what would need to change for genuine joint work to be more common.")
fx(110, "incriminate",
   "self-_____ ination",
   "The essay examines the right against being forced to _____ oneself — the privilege of not being compelled to provide evidence against oneself — as a limit on state power that is easy to dismiss in the abstract and essential in practice.")
fx(111, "castigate",
   "public _____ ing of individuals",
   "The essay examines the public tendency to _____ individuals as a social mechanism — the collective expression of moral condemnation — and asks whether it produces the accountability it claims to pursue or the appearance of accountability at the cost of the conditions for genuine reform.")
fx(112, "disparage",
   "twenty years _____ ing the approach",
   "He had spent twenty years ready to _____ the approach that had produced the finding he was now being asked to explain — a position that required some rhetorical management in the press conference.")

# ── Week 17 ─────────────────────────────────────────────────────────────────
fx(114, "virulent",
   "whether the _____ ness is a feature",
   "The essay examines _____ online discourse — the specific quality of hostility that digital contexts can amplify — and asks whether that virulence is a feature of the medium or of the conditions that bring people to the medium, concluding it is both.")
fx(114, "expedient",
   "between _____ ism — the tendency",
   "The essay distinguishes between _____ choices — the tendency to choose what works rather than what is right — and pragmatism, which is the tendency to evaluate what works within a framework of what is right, treating the framework as non-negotiable.")
fx(117, "dazzle",
   "the _____ ling effect of novel complexity",
   "The essay examines how novel complexity can _____ assessment — the tendency to attribute depth to things that are intricate, and insight to things that are opaque — as a cognitive habit that makes sophisticated-looking bad arguments harder to detect than simple bad arguments.")
fx(119, "edify",
   "books that _____ ied over books that entertained",
   "She chose books meant to _____ over books that entertained, and then spent fifteen years learning that the distinction was false — that the books that had changed her most had done it through the side door of pleasure rather than the front door of instruction.")
fx(119, "relinquish",
   "He _____ d his claim to the discovery",
   "He chose to _____ his claim to the discovery without bitterness — the evidence was clear that the same conclusion had been reached independently, and the credit was less important to him than being right — in a way that colleagues found either admirable or suspicious.")

# ── Week 18 ─────────────────────────────────────────────────────────────────
fx(123, "ambivalent",
   "examines _____ ence in political identity",
   "The essay examines being _____ in political identity — the person who holds competing loyalties that align on some questions and conflict on others — and argues that that divided stance is more accurate than consistency in most political domains, and that the pressure to resolve it into consistency is itself a distortion.")
fx(124, "unflappable",
   "examines _____ ness as a professional virtue",
   "The essay examines being _____ as a professional virtue and asks whether it is always appropriate — whether there are situations where the calm response is the wrong response, where what is needed is visible urgency rather than visible composure.")
fx(125, "culpable",
   "examines moral _____ ity and asks whether organizations can be _____",
   "The essay examines whether organizations can be _____ in the way individuals are — whether collective action can produce collective responsibility — finding the question of shared blame more difficult than standard accounts of institutional accountability acknowledge.")
fx(126, "aspire",
   "To _____ is not simply to want — wanting is passive, _____ ing implies direction",
   "To _____ is not simply to want — wanting is passive, while aiming with direction implies effort — and the distinction matters for understanding which desires are likely to produce action and which are likely to remain in the register of the wished-for.")
fx(126, "corroborate",
   "The _____ ing testimony arrived from an unexpected source",
   "The testimony that helped _____ the account arrived from an unexpected source — someone who had no relationship with the primary witness and no reason to support the account — and this independence was what gave the confirmation its evidential weight.")
fx(126, "hedonist",
   "different relationship to pleasure than _____ ism implies",
   "She was not a _____ — she was someone who had decided, deliberately, that the ratio of pleasure to other goods in her life had been too low for too long and had corrected it — which is a different relationship to pleasure than pure pleasure-seeking implies.")

# ── Week 19 ─────────────────────────────────────────────────────────────────
fx(127, "hedonist",
   "because _____ ism requires the pursuit of pleasure",
   "The critique of consumer culture as _____ misses the mark, the essay argues, because true pleasure-seeking requires the pursuit of pleasure as an organizing principle, and consumer culture is better described as the pursuit of status through the medium of goods, which is not the same thing.")
fx(128, "concede",
   "when _____ ing is intellectually honest",
   "The essay examines when it is intellectually honest to _____ — when evidence has changed or new arguments have been introduced — and when doing so is merely social, a response to pressure rather than to the weight of the counterevidence.")
fx(129, "inaccessible",
   "examines _____ ity in democratic governance",
   "The essay examines what remains _____ in democratic governance — the conditions that make participation technically possible and practically unavailable — as one of the mechanisms by which formal democracies produce substantively unequal outcomes.")
fx(131, "esoteric",
   "whether the _____ ness is a feature",
   "The essay examines _____ communities of practice — groups whose shared knowledge creates both internal coherence and external illegibility — and asks whether that obscurity is a feature that the community values or a cost that it hasn't tried to reduce.")
fx(131, "vacillate",
   "examines _____ ing leadership and asks whether the _____ ion reflects",
   "The essay examines leaders who _____ and asks whether that wavering reflects changing information (rational) or changing pressure (capitulation) — noting that the two can be distinguished by whether the direction changes in response to evidence or in response to whoever most recently expressed a strong view.")

# ── Week 20 ─────────────────────────────────────────────────────────────────
fx(134, "saturate",
   "visual quality of _____ ion, in both color and experience",
   "A fully _____ color is one in which the pigment has reached maximum intensity — nothing diluting it, nothing added — and the visual quality of total occupation, in both color and experience, is one of filling all available space.")
fx(135, "collaborate",
   "The _____ ation between the two organizations",
   "The decision to _____ between the two organizations had been described as a partnership and functioned as a vendor relationship — the power differential and the financial arrangement producing the actual structure beneath the language of mutual benefit.")
fx(135, "disparage",
   "The culture of _____ ing anything popular",
   "The culture ready to _____ anything popular was intellectually satisfying and epistemically unreliable — popularity and quality are not inversely related, and the assumption that they are produces a filter that eliminates good things along with bad ones.")
fx(135, "indignant",
   "what the _____ ation was actually a response to",
   "He became _____ when challenged in public — not when challenged in private, where he was capable of engaging with the substance — a difference that told his colleagues something about what that anger was actually a response to.")
fx(135, "invigorate",
   "A genuinely _____ ing argument is one that arrives when the reader's own thinking on the subject had run dry",
   "A genuinely strong argument can _____ a reader when their own thinking on the subject has run dry — it doesn't resolve the question but reopens it, making the reader feel that the subject still has something in it they haven't found.")
fx(135, "despondent",
   "chronic _____ ence in a community",
   "The essay argues that chronic _____ mood in a community is a social condition as much as a psychological one — produced by the accumulated evidence that effort doesn't produce proportional outcomes — and that treating it as purely individual overlooks the structural input.")
fx(136, "prescribe",
   "institution's _____ ription and the person's actual capacity",
   "A role that institutions _____ is one defined in advance of the person who will fill it — the expectations predetermined, the scope established — and the question of how much the institution's written expectations and the person's actual capacity align is what makes some hires successful and others not.")
fx(136, "dazzle",
   "The _____ ling display of competence in the interview",
   "The display of competence meant to _____ in the interview — the specific answers, the precision of the references, the range of the knowledge — had produced an offer, and the job had then been the test that interviews cannot be.")
fx(138, "cynical",
   "the _____ ism accurate in some domains",
   "His _____ worldview had been formed by a specific set of experiences and was applied to situations that the experiences hadn't prepared it for — accurate in some domains and error-inducing in others, with no reliable way to tell which was which.")
fx(139, "concede",
   "that _____ ing ground in a public debate",
   "The essay argues that to _____ ground in a public debate is experienced as more costly than it is — that the audience typically respects a genuine concession more than the continued defense of an indefensible position — and that the calculation keeps people defending positions they have privately abandoned.")

# ── Week 21 ─────────────────────────────────────────────────────────────────
fx(142, "rescind",
   "The offer was _____ d forty-eight hours after it was made",
   "The company chose to _____ the offer forty-eight hours after it was made — the changed circumstances being real, the timing being brutal — in a sequence that the recipient would describe for years as the specific combination of hope and loss that the interval had produced.")
fx(143, "rescind",
   "the _____ ion of rights",
   "The essay examines the formal decision to _____ rights — the removal of legal protections that had been established — as a distinct kind of change from the failure to establish rights in the first place, noting that that removal is experienced as a loss in a way that the original absence is not.")
fx(144, "amplify",
   "what the _____ ification implies",
   "The essay examines how certain institutions _____ certain voices — the press conference, the lecture hall, the published book — and asks what that boosting implies for whose contributions become part of the public record.")
fx(144, "intrude",
   "what is lost in the _____ ion",
   "The essay examines how commercial concerns _____ on domains that had previously been organized by different values — the market logic entering relationships, institutions, and practices that had operated on other principles — and asks what is lost in that encroachment.")
fx(147, "lionize",
   "gap between the _____ ing and her own assessment",
   "She had been celebrated in the community for an act that she found, in retrospect, less remarkable than the community had found it — the gap between the tendency to _____ her and her own assessment of what she had done being the source of a sustained discomfort.")
fx(147, "rescind",
   "The court _____ d the ruling not because",
   "The court chose to _____ the ruling not because the legal reasoning had been wrong — it had been sound at the time — but because the circumstances that had generated the ruling no longer existed, which removed the basis for its continued application.")
fx(147, "startle",
   "The _____ ing image — the photograph",
   "The image that could _____ a generation — the photograph that changed how people understood the war it was reporting — worked not by providing new information but by making the information that already existed suddenly impossible to abstract.")

# ── Week 22 ─────────────────────────────────────────────────────────────────
fx(149, "insolent",
   "reads as _____ ence in institutional contexts",
   "The essay argues that what reads as _____ in institutional contexts is sometimes confidence — the refusal to perform deference to authority that isn't warranted — and that the two are distinguished by whether the authority being declined is legitimate.")
fx(150, "convene",
   "The committee _____ d for the first time in three years",
   "The committee managed to _____ for the first time in three years — the urgency that had been insufficient to overcome the scheduling obstacle for three years having become sufficient — in a gathering that the previous three years without meeting had made more consequential than it would otherwise have been.")
fx(150, "ratify",
   "The treaty was _____ ed by enough signatories",
   "Enough signatories agreed to _____ the treaty for it to be binding and not enough for it to be effective — the formal threshold having been met and the practical requirement of the parties most relevant to the subject matter having not been.")
fx(150, "fabricate",
   "examines the _____ ion of consensus",
   "The essay examines the urge to _____ consensus — the presentation of a manufactured agreement as though it were organic — as a political strategy that doesn't require any individual to lie, only to participate in an arrangement that collectively produces a false impression.")
fx(151, "ratify",
   "examines _____ ication as a political process",
   "The essay examines the process to _____ an agreement as a political act — the formal confirmation by the bodies whose consent makes it legitimate — and asks whether that confirmation process serves the legitimacy function or has become a procedural formality that can no longer do the work it was designed for.")
fx(151, "revive",
   "cost of _____ ing it",
   "The essay examines what it takes to _____ a failing institution — whether recovery is possible from within, what it requires from outside, and whether the institution being restored is worth the cost of restoring it.")
fx(152, "inscrutable",
   "the _____ ability was either a professional discipline",
   "The expression was _____ — the face doing nothing that allowed the observer to infer the state behind it — and that unreadability was either a professional discipline or a temperamental fact, and the people in the room had different theories.")
fx(152, "wade",
   "avoid the _____ ing when the situation requires it",
   "The essay examines what it takes to _____ into a difficult conversation — the conditions that make starting possible, the things that make it feel like too much, and what it costs to avoid stepping in when the situation requires it.")
fx(153, "ratify",
   "The board _____ ed the decision that the executive team had already made — the formal _____ ication following",
   "The board moved to _____ the decision that the executive team had already made — the formal confirmation following the substantive decision by three months — in a sequence that confirmation was supposed to precede rather than follow.")
fx(154, "confound",
   "and the _____ ion produced exactly the policy errors",
   "The two categories were _____ in the popular account — treated as the same thing when they were related but distinct — and that mixing produced exactly the policy errors that maintaining the distinction would have prevented.")
fx(154, "nostalgia",
   "She felt _____ ia for a time she hadn't lived through",
   "She felt _____ for a time she hadn't lived through — the specific longing for a period she knew only from accounts and images — in a form of longing that the essay treats as the reconstruction of an imagined past rather than the memory of an actual one.")

# ── Week 23 ─────────────────────────────────────────────────────────────────
fx(157, "detached",
   "what the _____ ment costs as well as what it provides",
   "The essay examines _____ professional practice — the doctor, the judge, the auditor whose effectiveness depends on the absence of the personal investment that would compromise their judgment — and asks what that distance costs as well as what it provides.")
fx(157, "sparse",
   "aesthetic produced by _____ ity is related to",
   "The essay examines _____ landscapes — environments where the limited resources impose a specific economy of form — and finds that the aesthetic produced by scarcity is related to but distinct from the aesthetic of abundance, each revealing different things about the relationship between life and its conditions.")
fx(158, "mollify",
   "what _____ ies genuine grievances",
   "The essay examines what can _____ genuine grievances — as opposed to performed ones — and finds that the response that works for one rarely works for the other.")
fx(158, "placate",
   "whether _____ ation is always a bad faith move",
   "The essay examines the impulse to _____ in institutional settings — the gesture toward accommodation that maintains the existing arrangement — and asks whether that soothing move is always bad faith or whether it is sometimes the appropriate response to a grievance that is real but for which the immediate demand is disproportionate.")
fx(159, "assuage",
   "a grief that resists _____ ment",
   "Nothing could _____ the grief in the first months — the expressions of sympathy received, the rituals performed, the passage of time beginning — and the essay is about the specific quality of a grief that resists soothing.")
fx(160, "reprove",
   "examines public _____ al — the correction delivered",
   "The essay examines the public urge to _____ — the correction delivered in front of an audience — as a social mechanism and asks what it accomplishes beyond the private reproach, finding that the public element is sometimes necessary to the function and sometimes gratuitous.")
fx(161, "placate",
   "The _____ ing tone of the statement",
   "The tone meant to _____ in the statement — the careful language that offered something to everyone and committed to nothing — was exactly what the moment required if the goal was to get through the moment, and was exactly wrong if the goal was to address the underlying problem.")

# ── Week 24 ─────────────────────────────────────────────────────────────────
fx(162, "reprove",
   "The _____ al was gentle in form and unambiguous in content",
   "The decision to _____ was gentle in form and unambiguous in content — the tone managing the relationship while the content addressed the problem — in a calibration that was harder to achieve than either bluntness or evasion.")
fx(165, "consecrate",
   "examines _____ ion in secular contexts",
   "The essay examines the urge to _____ in secular contexts — the dedication of a building, a project, a relationship to a purpose that is understood as larger than ordinary purposes — and asks whether secular dedication accomplishes the same things that religious dedication does.")
fx(166, "cultivate",
   "and the _____ ation was visible in the fact of the relationship",
   "The relationship had been built deliberately — the time invested, the specific interests attended to, the presence maintained across intervals when the relationship would otherwise have lapsed — and the effort to _____ it was visible in the fact of the relationship more than in any specific act within it.")
fx(167, "console",
   "The _____ ing function of art",
   "The power of art to _____ — the way certain works reduce the isolation of difficult experience by demonstrating that the experience is not unique — was what she valued most about the novels she returned to in difficult periods.")
fx(167, "denounce",
   "what the _____ iation accomplishes beyond the expression of disapproval",
   "The essay examines the choice to _____ as a political act — the public identification of a person or practice as wrong — and asks what public condemnation accomplishes beyond the expression of disapproval: whether it produces change, whether it distributes accountability, whether it serves the people who have been harmed.")
fx(167, "nonchalant",
   "examines _____ ance as a social style",
   "The essay examines being _____ as a social style — the studied casualness, the affect of being undisturbed — and asks whether that casualness reflects the internal state or is a presentation strategy that may or may not correspond to it.")
fx(167, "indeterminate",
   "comfortable with _____ ate answers",
   "She was comfortable with _____ answers — with 'probably', 'tends to', 'in most but not all cases' — in a way that her interviewers, who wanted definite answers, sometimes experienced as evasion rather than accuracy.")
fx(168, "convoluted",
   "was designed to be _____ ed, the complexity being the point",
   "The _____ financial structure — the layers of holding companies, the jurisdictions, the offsetting obligations — had complexity as the point: the purpose of the structure was to make the purpose of the structure difficult to determine.")
fx(168, "denounce",
   "the alternative to _____ ing was the continuation",
   "She chose to _____ the colleague not from anger — the anger was present but not the motivation — but from the calculation that the alternative to speaking out was the continuation of a harm that others would be subjected to.")

# ── Week 25 ─────────────────────────────────────────────────────────────────
fx(169, "immerse",
   "The _____ ive experience of the exhibit",
   "The exhibit was designed to _____ visitors — the full physical environment rather than the objects in it — and was either the museum's most significant curatorial achievement or a distraction from the objects, depending on whether you thought the context or the content was the point.")
fx(169, "startle",
   "distinguishes _____ ing from shocking",
   "The essay distinguishes events that _____ from events that shock — the startling event is unexpected; the shocking event is unexpected and, in some way, violates something important — noting that not every surprise is a shock and not every shock is merely a surprise.")
fx(169, "intrude",
   "The _____ ion of the external evaluation team",
   "The decision to let outsiders _____ — the external evaluation team interrupting the internal process — was either a check on the process or a disruption of it, and the answer depended on whether the internal process was functioning as it should.")
fx(170, "lionize",
   "the _____ ization would attach to a version of the work",
   "He resisted the urge of others to _____ him not from false modesty but from the specific understanding that that celebration would attach to a version of the work that was simpler than the work, and that the attachment would make the actual work harder to reach.")
fx(170, "insolent",
   "what reads as _____ ence in institutional contexts",
   "The essay argues that what reads as _____ in institutional contexts is sometimes confidence — the refusal to perform deference to authority that isn't warranted — and that the two are distinguished by whether the authority being declined is legitimate.")
fx(170, "profligate",
   "_____ igacy is spending without regard",
   "The essay distinguishes _____ from generous — generosity is giving without expectation of return; reckless spending without regard for what is sustainable is different — noting that the two can look identical in the short term and produce very different outcomes over time.")
fx(171, "fabricate",
   "what _____ ation tells us about the relationship",
   "The essay asks what it means to _____ an account of the relationship between truth and the social arrangements that produce what is taken for truth — noting that the manufactured version is often more persuasive than the real one, because it has been designed for persuasion in a way that reality hasn't.")
fx(172, "degenerate",
   "biological _____ ion has a specific mechanism",
   "The _____ tissue — the cells that had lost the characteristics of the healthy version — were a clinical finding and a metaphor that the essay uses carefully, noting that the biological decline has a specific mechanism that social decline may or may not share.")
fx(173, "enervate",
   "the project showed the _____ ment in its pace",
   "The controversy had continued to _____ the project — the energy that should have gone into the work going into the management of the controversy — and the project showed that exhaustion in its pace and its quality.")
fx(174, "console",
   "while _____ ing acknowledges the loss",
   "The essay argues that being comforted is different from efforts to _____ — that comfort changes the emotional state, while true comforting acknowledges the loss without requiring the emotional state to change — and that the distinction matters for understanding what grieving people actually need.")
fx(174, "deplore",
   "that _____ ing is a beginning rather than a conclusion",
   "The essay argues that to _____ is a beginning rather than a conclusion — that the expression of disapproval identifies a value that is at stake but doesn't engage with what maintains the thing being criticized or what would actually change it.")
fx(174, "halting",
   "impatience with _____ ness sometimes produces pressures",
   "The essay argues that _____ progress is not failed progress — that some changes happen slowly by necessity, not by accident — and that impatience with slow progress sometimes produces pressures to accelerate that make the eventual destination less good than the slower path would have reached.")
fx(175, "prevaricate",
   "that the _____ ation was difficult to identify",
   "The politician continued to _____ with such practiced fluency that the evasion was difficult to identify in the moment — the appearance of forthrightness (the volume of speech, the specific detail) concealing the absence of a direct answer.")


def apply_all() -> None:
    applied = 0
    missing = []
    ambiguous = []

    for (day, word), pairs in sorted(FIXES.items()):
        path = ED / f"Day{day}_exercises.json"
        if not path.exists():
            missing.append(f"MISSING FILE Day{day} ({word})")
            continue
        data = json.loads(path.read_text(encoding="utf-8"))
        questions = data.get("questions", [])
        changed = False
        for old, new in pairs:
            if new is None:
                continue
            matches = [
                (i, q) for i, q in enumerate(questions)
                if (q.get("word") or "").lower() == word
                and old in (q.get("question") or "")
            ]
            if not matches:
                # already fixed?
                if any(
                    (q.get("word") or "").lower() == word and new == (q.get("question") or "")
                    for q in questions
                ):
                    continue
                missing.append(f"Day{day} {word}: no match for old snippet:\n  {old[:80]}...")
                continue
            if len(matches) > 1:
                ambiguous.append(f"Day{day} {word}: {len(matches)} matches for {old[:60]}")
            for i, q in matches:
                if q["question"] != new:
                    questions[i]["question"] = new
                    changed = True
                    applied += 1
                    print(f"✓ Day{day} {word}")
        if changed:
            path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print(f"\nApplied: {applied}")
    if missing:
        print(f"\nMissing ({len(missing)}):")
        for m in missing:
            print(" -", m)
    if ambiguous:
        print(f"\nAmbiguous ({len(ambiguous)}):")
        for a in ambiguous:
            print(" -", a)


if __name__ == "__main__":
    apply_all()
