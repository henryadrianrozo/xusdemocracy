// Where each state stands on certifying the 3 November 2026 general election.
//
// WHY: the post-election notice used to tell everyone "results become official
// when each state certifies them". Four weeks out, most states have, so that
// line now only appears for a state that has not, and goes quiet on its own
// once that state's legal deadline passes.
//
// CHECKED 28-29 November 2026. Three kinds of entry:
//   ['certified', date]  confirmed by the state's own release or a news report
//                        of the certification (sources below). Shows nothing.
//   ['due', date|null]   not certified yet, deadline still ahead (or no fixed
//                        date in law). Shows the pending line until the date.
//   ['unconfirmed']      the legal deadline has passed but no report of the
//                        certification was found. Shows nothing: the site does
//                        not claim these are certified, and it does not invent
//                        a delay either. Worth a click on the state's own page.
//
// Deadlines: Ballotpedia's "Election results certification dates, 2026", as
// tabulated by Election Tracker
// (https://electiontracker.live/blog/certification-deadlines-by-state-2026.html),
// which notes CA and WA were confirmed against those states' 2026 calendars.
//
// Certified, with sources:
//   AL 23 Nov  WSFA, Alabama Daily News (State Canvassing Board; one state
//              senate recount, no federal or statewide race affected)
//   AK 23 Nov  Anchorage Daily News, "Division of Elections certifies"
//   AZ 23 Nov  Arizona Mirror
//   CO 27 Nov  Colorado Secretary of State news release PR20261127
//   CT 25 Nov  Stamford Advocate (U.S. House and General Assembly; statewide
//              executive offices follow by 3 Dec under state law)
//   ID 24 Nov  Idaho Capital Sun / Boise State Public Radio / KREM
//   MI 23 Nov  michigan.gov/sos news release
//   MN 19 Nov  Minnesota Secretary of State (recount pending in CD 1, see
//              lib/results2026.js UNDECIDED)
//   NM 24 Nov  New Mexico Secretary of State news release
//   NC 24 Nov  NC State Board of Elections, via Yahoo News
//   UT 23 Nov  Utah News Dispatch
export const CERTIFICATION = {
  AL: ['certified', '2026-11-23'],
  AK: ['certified', '2026-11-23'],
  AZ: ['certified', '2026-11-23'],
  AR: ['due', '2026-12-18'],
  CA: ['due', '2026-12-11'],
  CO: ['certified', '2026-11-27'],
  CT: ['certified', '2026-11-25'],
  DE: ['due', null],
  DC: ['due', '2026-12-02'],
  FL: ['unconfirmed'],
  GA: ['unconfirmed'],
  HI: ['due', null],
  ID: ['certified', '2026-11-24'],
  IL: ['due', '2026-12-04'],
  IN: ['unconfirmed'],
  IA: ['due', '2026-11-30'],
  KS: ['due', '2026-12-01'],
  KY: ['unconfirmed'],
  LA: ['unconfirmed'],
  ME: ['unconfirmed'],
  MD: ['due', '2026-12-03'],
  MA: ['unconfirmed'],
  MI: ['certified', '2026-11-23'],
  MN: ['certified', '2026-11-19'],
  MS: ['due', null],
  MO: ['due', '2026-12-08'],
  MT: ['due', '2026-11-30'],
  NE: ['due', '2026-11-30'],
  NV: ['unconfirmed'],
  NH: ['due', null],
  NJ: ['due', '2026-12-03'],
  NM: ['certified', '2026-11-24'],
  NY: ['due', '2026-12-09'],
  NC: ['certified', '2026-11-24'],
  ND: ['unconfirmed'],
  // Ohio's 4 December date is the county canvass deadline; the secretary of
  // state certifies after it, on a date not fixed in law.
  OH: ['due', null],
  OK: ['unconfirmed'],
  OR: ['due', '2026-12-10'],
  PA: ['due', null],
  RI: ['due', null],
  SC: ['unconfirmed'],
  SD: ['unconfirmed'],
  TN: ['due', null],
  TX: ['due', '2026-12-07'],
  UT: ['certified', '2026-11-23'],
  VT: ['unconfirmed'],
  VA: ['due', '2026-12-07'],
  WA: ['due', '2026-12-03'],
  WV: ['due', '2026-12-03'],
  WI: ['due', '2026-12-01'],
  WY: ['unconfirmed']
};

const shortDate = (iso) =>
  new Date(iso + 'T12:00:00Z').toLocaleDateString('en-US', {
    month: 'long',
    day: 'numeric',
    timeZone: 'UTC'
  });

// One short sentence for a state still certifying, or null.
export function certificationNote(state, stateName, now = new Date()) {
  const c = CERTIFICATION[state];
  if (!c || c[0] !== 'due') return null;
  const [, due] = c;
  // Past the deadline: stop saying it is pending rather than guess.
  if (due && now >= new Date(due + 'T23:59:59Z')) return null;
  const who = stateName || 'the state';
  return due
    ? `${who} is still certifying its results, due by ${shortDate(due)}.`
    : `${who} has not certified its results yet.`;
}
