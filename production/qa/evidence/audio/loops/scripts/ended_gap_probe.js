const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch({ args: ['--autoplay-policy=no-user-gesture-required'] });
  const p = await b.newPage();
  await p.goto('http://127.0.0.1:' + process.argv[2] + '/index.html');
  await p.evaluate(() => window.go());
  console.log(JSON.stringify(await p.evaluate(() => window.result)));
  await b.close();
})();
