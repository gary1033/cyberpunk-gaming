// Called by tools/verify_route_guide.py in the same offline page as the planner.
// These are UI combinations. The story playthroughs live in the Godot tests.
() => {
  const all = [...document.querySelectorAll('.pickgrid input')];
  const control = id => document.getElementById(id);
  const identifiers = all.map(item => item.value);
  const expected = {
    family_greeting: 'family_memory_clip',
    ajie_shift: 'abyss_surveillance_delay_log',
    hao_ran_reply: 'clinic_anonymous_case_note',
    snake_guarantee: 'data_chip'
  };
  function check(ok, detail) {
    if (!ok) throw new Error(detail + ' | ' + all.filter(e => e.checked).map(e => e.value).join(','));
  }
  check(all.length === 17 && new Set(identifiers).size === 17, 'unexpected first-read options');
  let plans = 0;
  const counts = Array(9).fill(0);
  for (let mask = 0; mask < 2 ** all.length; mask++){
    const want = identifiers.filter((id, i) => mask & (1 << i));
    if (want.length > 8) continue;
    counts[want.length]++;
    const selected = new Set(want);
    const requested = [...want, 'refused', 'first_question=payer', 'family_greeting=taps',
      'ajie_shift=appeal', 'hao_ran_reply=paper', 'snake_guarantee=named'];
    restorePlan(requested);
    const left = 8 - want.length;
    check(control('left').textContent.startsWith('剩 ' + left + ' 次'), 'wrong number of readings');
    check(all.every(e => e.checked === selected.has(e.value)), 'lost or unearned reading');
    check(all.every(e => e.disabled === (!left && !e.checked)), 'cannot change order at the limit');
    const payer = selected.has('masked_client_receipt');
    const wake = selected.has('kai_eye_glitch_log');
    check(control('questions').childElementCount === 1 + Number(payer) + Number(wake), 'unearned question');
    check(control('first_question').value === (payer ? 'payer' : ''), 'payer question retained');
    let characters = 0;
    for(const [key, required] of Object.entries(expected)){
      const active = selected.has(required);
      check(control(key).disabled === !active, key + ' eligibility');
      const completes = active && (key !== 'ajie_shift' || selected.has('scan_ajie_receipt'));
      check(Boolean(control(key).value) === completes, key + ' commitment');
      if (completes) characters++;
    }
    check(control('ending-lines').querySelectorAll('p').length === 3 * characters, 'inherited an unearned scene');
    const twoClocks = selected.has('street_camera_gap') && selected.has('eleven_pm_call_log');
    check(control('followups').textContent.includes('23:04') === twoClocks, 'call and camera gate');
    plans++;
  }

  let variations = 0;
  const evidence = [...Object.values(expected), 'masked_client_receipt', 'kai_eye_glitch_log', 'scan_ajie_receipt', 'decoded'];
  for (const transaction of ['sold', 'refused'])
  for (const family of ['', 'taps', 'kitchen'])
  for (const shift of ['', 'appeal', 'log'])
  for (const clinic of ['', 'paper', 'phone'])
  for (const guarantee of ['', 'named', 'private'])
  for (const question of ['', 'dinner', 'message', 'wake', 'payer']) {
    const requested = [...evidence, transaction, 'first_question=' + question, 'family_greeting=' + family,
      'ajie_shift=' + shift, 'hao_ran_reply=' + clinic, 'snake_guarantee=' + guarantee];
    restorePlan(requested);
    const answers = control('personal-lines').textContent;
    const outcome = control('ending-lines').textContent;
    check(outcome.includes('空白的貨號欄') === (transaction === 'refused' && guarantee === 'named'), 'empty shipment field');
    check(outcome.includes('第一份副本') === (transaction === 'sold' && guarantee === 'named'), 'accepted copy');
    check(outcome.includes('未能核實') === (guarantee === 'private'), 'private promise');
    check(answers.includes('下回換我唱') === (family === 'taps'), 'home greeting');
    check(answers.includes('修冰箱') === (family === 'kitchen'), 'kitchen greeting');
    check(outcome.includes('申訴通知') === (shift === 'appeal'), 'voluntary appeal');
    check(outcome.includes('雙聯交班簿') === (shift === 'log'), 'anonymous log');
    check(outcome.includes('掛到你的床欄') === (clinic === 'paper'), 'paper reply');
    check(outcome.includes('喀啦作響') === (clinic === 'phone'), 'phone reply');
    check(answers.includes('倉庫日記') === Boolean(question), 'blank question');
    check(control('first_question').value === question, 'wrong office question');
    variations++;
  }
  restorePlan([]);
  return {plans, counts, variations};
}
