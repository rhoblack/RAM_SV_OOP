const puppeteer = require('puppeteer');
const fs = require('fs');
const path = require('path');

const baseDir = path.dirname(path.dirname(__dirname));
const printDir = path.join(baseDir, 'output', '인쇄용', 'manuscripts');
const pdfDir = path.join(baseDir, 'output', 'pdf');

// Create PDF output directory
if (!fs.existsSync(pdfDir)) {
  fs.mkdirSync(pdfDir, { recursive: true });
}

const chapters = [
  { name: 'Chapter 01', file: 'part1/chapter01.html', output: 'chapter01.pdf' },
  { name: 'Chapter 02', file: 'part2/chapter02.html', output: 'chapter02.pdf' },
  { name: 'Chapter 03', file: 'part3/chapter03.html', output: 'chapter03.pdf' }
];

async function generatePDF() {
  const browser = await puppeteer.launch({
    headless: 'new',
    args: ['--no-sandbox', '--disable-setuid-sandbox']
  });

  console.log('📄 A4 PDF 생성 시작\n');

  let totalPages = 0;
  let totalSize = 0;

  for (const chapter of chapters) {
    try {
      const htmlPath = path.join(printDir, chapter.file);
      const pdfPath = path.join(pdfDir, chapter.output);
      const fileUrl = `file:///${htmlPath.replace(/\\/g, '/')}`;

      console.log(`⏳ ${chapter.name} 생성 중...`);

      const page = await browser.newPage();
      await page.goto(fileUrl, { waitUntil: 'networkidle2' });

      // Generate PDF with A4 settings
      await page.pdf({
        path: pdfPath,
        format: 'A4',
        margin: {
          top: '20mm',
          right: '20mm',
          bottom: '20mm',
          left: '25mm'
        },
        printBackground: true,
        preferCSSPageSize: true
      });

      await page.close();

      // Get file stats
      const stats = fs.statSync(pdfPath);
      const fileSizeKB = (stats.size / 1024).toFixed(2);

      // Count pages (approximate: check PDF content)
      const pdfContent = fs.readFileSync(pdfPath, 'binary');
      const pageMatches = pdfContent.match(/\/Type\s*\/Page[^s]/g);
      const pageCount = pageMatches ? pageMatches.length : '?';

      totalPages += pageCount !== '?' ? pageCount : 0;
      totalSize += stats.size;

      console.log(`✅ ${chapter.name}`);
      console.log(`   📄 ${pageCount} 페이지 | 📦 ${fileSizeKB}KB | 📍 ${pdfPath}\n`);

    } catch (error) {
      console.error(`❌ ${chapter.name} 생성 실패:`, error.message);
    }
  }

  await browser.close();

  // Final report
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('📊 PDF 생성 완료 요약\n');
  console.log(`총 페이지: ${totalPages}개`);
  console.log(`총 파일 크기: ${(totalSize / 1024).toFixed(2)}KB`);
  console.log(`출력 폴더: ${pdfDir}`);
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
}

generatePDF().catch(err => {
  console.error('❌ 오류:', err);
  process.exit(1);
});
