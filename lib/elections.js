import { voteGovUrl } from './states';
import { pollingPlaceUrl } from './pollingplace';
import { PRIMARIES_2026 } from './primaries';
import { generalElectionDate } from './legislatures';
import { certificationNote } from './certification';

// Election data: 2026 primaries per state (NCSL) + the federal general.
// Sources are statutory but subject to change, so we always link users to
// their official state election office to verify.

// General elections are set by federal statute (the Tuesday after the first
// Monday in November), so they can be computed rather than hand-entered. That
// is what keeps the site from emptying out after 3 November 2026. Primary
// dates are different: each state sets its own, and the 2028 ones are not
// published yet, so none are listed. Silence is honest, a guessed date is not.
export const GENERALS = [
  {
    year: 2026,
    label: '2026 General Election (Midterms)',
    description:
      'All 435 U.S. House seats, 33+ U.S. Senate seats, most governorships, and thousands of state legislative seats.',
    why: 'Called the midterms because they fall in the middle of a president’s four year term. The presidency is not on this ballot. Control of Congress is.'
  },
  {
    year: 2028,
    label: '2028 General Election (Presidential)',
    description:
      'The presidency, all 435 U.S. House seats, about a third of the U.S. Senate, and many state and local offices.',
    why: 'A presidential election comes every four years. The presidency is on the ballot, and a new Congress is elected with it.'
  }
].map((g) => ({ ...g, date: isoDate(generalElectionDate(g.year)) }));

function isoDate(d) {
  const pad = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
}

function daysUntil(dateStr) {
  const d = new Date(dateStr + 'T00:00:00');
  return Math.ceil((d - new Date()) / (1000 * 60 * 60 * 24));
}

// Returns the next few elections (today onward) for a state, soonest first.
export function getUpcomingElections(state, stateFullName, limit = 3) {
  const events = [
    ...(PRIMARIES_2026[state] || []).map((e) => ({
      name: e.label,
      date: e.date,
      description: e.description ?? null
    })),
    ...GENERALS.map((g) => ({
      name: g.label,
      date: g.date,
      description: g.description,
      why: g.why
    }))
  ];

  // daysUntil compares UTC midnight of the election date against the current
  // instant, computed on the server (Vercel runs in UTC). Filtering at
  // `>= 0` drops the election the moment UTC midnight ticks over to the day
  // after the date, which in Pacific/Mountain time is still afternoon on
  // Election Day, and in Hawaii (polls close 8pm HST) is still morning of
  // the *next* day. There is no per-visitor timezone here to fix this
  // precisely, so this keeps a one-day grace window, comfortably covering
  // every US time zone's polls-closing time, and clamps the displayed count
  // so it never renders negative during that grace day. Deliberate
  // approximation, not per-visitor-accurate. Do not "simplify" back to
  // `>= 0`.
  const upcoming = events
    .map((e) => ({ ...e, daysUntil: daysUntil(e.date) }))
    .filter((e) => e.daysUntil >= -1)
    .map((e) => ({ ...e, daysUntil: Math.max(0, e.daysUntil) }))
    .sort((a, b) => a.date.localeCompare(b.date))
    .slice(0, limit);

  return {
    elections: upcoming,
    transition: getTransitionNotice(state, stateFullName),
    registrationUrl: stateFullName ? voteGovUrl(stateFullName) : 'https://vote.gov',
    pollingPlaceUrl: pollingPlaceUrl(state),
    note: 'Dates are set by state law but can change. Always verify with your official state election office.'
  };
}

// The stretch between an election and the day its winners are sworn in, when
// "who represents me" and "who just won" have different answers. Everything
// this site lists is who is serving now, with the winner noted on each card
// (lib/results2026.js for Congress, lib/governors.js for governors). This
// notice says so, so nobody reads a sitting incumbent as a claim about the
// result. The 20th Amendment seats the new Congress on 3 January.
//
// Certification is state by state (lib/certification.js): the notice mentions
// it only for a state that is still certifying, and drops it after the
// state's deadline.
const TRANSITIONS = [
  {
    from: '2026-11-04',
    until: '2027-02-01',
    text:
      'The November 3, 2026 general election is over. The officials on this page are the ones serving today. Where a congressional or governor’s seat was on the ballot, its card notes who won. New members of Congress take office January 3, 2027.'
  }
];

export function getTransitionNotice(state, stateFullName, now = new Date()) {
  const today = now.toISOString().slice(0, 10);
  const t = TRANSITIONS.find((x) => today >= x.from && today < x.until);
  if (!t) return null;
  const cert = state ? certificationNote(state, stateFullName, now) : null;
  return cert ? `${t.text} ${cert}` : t.text;
}
