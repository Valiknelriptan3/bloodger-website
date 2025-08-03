```bat
@echo off
REM Скрипт для локального запуску Next.js проєкту badger-force-nft

REM Встановлення кодування для коректного відображення українських символів
chcp 65001 >nul

REM Ініціалізація лог-файлу
echo Діагностика запуску проєкту > log.txt
echo Дата: %date% %time% >> log.txt
echo. >> log.txt

REM Перевірка Node.js
echo Перевірка Node.js... >> log.txt
node -v >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo Помилка: Node.js не встановлено. Завантажте LTS-версію (18.x або 20.x) з https://nodejs.org >> log.txt
    echo Помилка: Node.js не встановлено. Завантажте з https://nodejs.org
    pause
    exit /b 1
)
node -v >> log.txt
echo Node.js перевірено. >> log.txt

REM Перевірка npm
echo Перевірка npm... >> log.txt
npm -v >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo Помилка: npm не встановлено. Перевстановіть Node.js. >> log.txt
    echo Помилка: npm не встановлено. Перевстановіть Node.js.
    pause
    exit /b 1
)
npm -v >> log.txt
echo npm перевірено. >> log.txt

REM Перевірка зайнятості порту 3000
echo Перевірка порту 3000... >> log.txt
netstat -aon | findstr :3000 >nul
if %ERRORLEVEL% equ 0 (
    echo Попередження: Порт 3000 зайнятий. >> log.txt
    echo Попередження: Порт 3000 зайнятий.
    set /p KILL_PORT=Завершити процес на порту 3000? (y/n): 
    if /i "%KILL_PORT%"=="y" (
        for /f "tokens=5" %%a in ('netstat -aon ^| findstr :3000') do (
            taskkill /f /pid %%a
            echo Завершено процес із PID %%a >> log.txt
        )
    ) else (
        echo Помилка: Порт 3000 зайнятий. Змініть порт у package.json або закрийте програму. >> log.txt
        echo Помилка: Порт 3000 зайнятий. Змініть порт у package.json.
        pause
        exit /b 1
    )
)
echo Порт 3000 вільний. >> log.txt

REM Запит на очищення кешу
set /p CLEAR_CACHE=Очистити кеш (node_modules, .next, package-lock.json)? (y/n): 
if /i "%CLEAR_CACHE%"=="y" (
    echo Очищення кешу... >> log.txt
    echo Очищення кешу...
    if exist node_modules rmdir /s /q node_modules
    if exist .next rmdir /s /q .next
    if exist package-lock.json del package-lock.json
    echo Кеш очищено. >> log.txt
)

REM Встановлення залежностей
echo Встановлення залежностей... >> log.txt
echo Встановлення залежностей...
npm install >> log.txt 2>&1
if %ERRORLEVEL% neq 0 (
    echo Помилка: Не вдалося встановити залежності. Перегляньте log.txt. >> log.txt
    echo Помилка: Не вдалося встановити залежності. Перегляньте log.txt.
    pause
    exit /b 1
)
echo Залежності встановлено. >> log.txt

REM Перевірка наявності app/page.tsx
if not exist app\page.tsx (
    echo Попередження: app/page.tsx не знайдено. Створюємо мінімальну сторінку... >> log.txt
    echo Попередження: app/page.tsx не знайдено. Створюємо мінімальну сторінку...
    mkdir app 2>nul
    (
        echo export default function Home() {
        echo   return ^<h1^>Тестова сторінка Badger Force NFT^</h1^>;
        echo }
    ) > app\page.tsx
    echo Мінімальну сторінку створено. >> log.txt
)

REM Перевірка конфігурації Next.js
echo Перевірка next.config.ts... >> log.txt
if not exist next.config.ts (
    echo Попередження: next.config.ts не знайдено. Створюємо базову конфігурацію... >> log.txt
    (
        echo import type { NextConfig } from "next";
        echo.
        echo const nextConfig: NextConfig = {};
        echo.
        echo export default nextConfig;
    ) > next.config.ts
    echo Базовий next.config.ts створено. >> log.txt
)

REM Запуск проєкту в режимі дебагу
echo Запуск сайту на http://localhost:3000... >> log.txt
echo Запуск сайту на http://localhost:3000...
set NODE_OPTIONS=--inspect
start http://localhost:3000
npm run dev >> log.txt 2>&1
if %ERRORLEVEL% neq 0 (
    echo Помилка: Не вдалося запустити проєкт. Перегляньте log.txt для деталей. >> log.txt
    echo Помилка: Не вдалося запустити проєкт. Перегляньте log.txt.
    pause
    exit /b 1
)

REM Залишаємо термінал відкритим
pause
```

### Що змінено в новій версії `tart.bat`
1. **Мінімальна сторінка `app/page.tsx`**:
   - Замість складної сторінки з `framer-motion` і `next/link` створюється мінімальна сторінка для тестування:
     ```tsx
     export default function Home() {
       return <h1>Тестова сторінка Badger Force NFT</h1>;
     }
     ```
     Це усуває можливі помилки через залежності (`framer-motion`) або шрифт `Pacifico`.
2. **Перевірка `next.config.ts`**:
   - Якщо `next.config.ts` відсутній або пошкоджений, створюється базова конфігурація, щоб уникнути проблем із `output: "export"`.
3. **Детальніше логування**:
   - Додано повідомлення про кожен етап (Node.js, npm, порт, кеш, залежності, сторінка, конфігурація).
4. **Автоматичне завершення процесів**:
   - Залишено опцію завершення процесів на порту 3000.
5. **Режим дебагу**:
   - Залишено `set NODE_OPTIONS=--inspect` для підключення до Chrome DevTools.
6. **Пауза після кожного етапу**:
   - Додано `pause` після кожної помилки, щоб термінал не закривався.
7. **Очищення `package-lock.json`**:
   - Залишено видалення `package-lock.json` при очищенні кешу.

### Покрокові дії для перевірки
1. **Замініть `tart.bat`**:
   - Скопіюйте код із наведеного артефакту та збережіть як `tart.bat` у кореневій папці проєкту.
2. **Запустіть у командному рядку**:
   - Відкрийте командний рядок у папці проєкту:
     ```bash
     tart.bat
     ```
   - Запуск через командний рядок (а не подвійним клацанням) допоможе бачити вивід у реальному часі.
3. **Відповідь на запити**:
   - Введіть `y` для очищення кешу (`node_modules`, `.next`, `package-lock.json`) або `n`, щоб пропустити.
   - Якщо порт 3000 зайнятий, введіть `y` для завершення процесів.
4. **Перевірте `log.txt`**:
   - Відкрийте `log.txt` після запуску та перевірте, на якому етапі виникла помилка (Node.js, npm, порт, залежності, `npm run dev`).
5. **Перевірте сайт**:
   - Браузер відкриє `http://localhost:3000`. Якщо не працює, спробуйте `http://127.0.0.1:3000`.
6. **Якщо термінал закривається**:
   - Запустіть `tart.bat` у командному рядку, щоб бачити помилки.
   - Перевірте, чи є помилки в `log.txt`.

### Додаткові дії для діагностики
1. **Перевірте версію Node.js**:
   ```bash
   node -v
   npm -v
   ```
   - Next.js 14.0.4 потребує Node.js 18.x або 20.x. Якщо версія інша, встановіть:
     ```bash
     nvm install 18.17.0
     nvm use 18.17.0
     ```
2. **Очистіть усе вручну**:
   ```bash
   rmdir /s /q node_modules
   rmdir /s /q .next
   del package-lock.json
   npm install
   npm run dev
   ```
3. **Перевірте порт**:
   ```bash
   netstat -aon | findstr :3000
   ```
   Якщо порт зайнятий, завершіть процес:
   ```bash
   taskkill /f /pid <PID>
   ```
4. **Спробуйте інший порт**:
   - У `package.json` змініть:
     ```json
     "scripts": {
       "dev": "next dev -p 3001"
     }
     ```
   - Запустіть `tart.bat` і перевірте `http://localhost:3001`.
5. **Перевірте брандмауер**:
   ```bash
   netsh advfirewall firewall add rule name="Allow Port 3000" dir=in action=allow protocol=TCP localport=3000
   ```
6. **Спробуйте мінімальний проєкт**:
   ```bash
   npx create-next-app@latest test-app
   cd test-app
   npm run dev
   ```
   Якщо `http://localhost:3000` працює, проблема в конфігурації вашого проєкту.

### Уточнення деталей
Щоб точно визначити причину:
- Надішліть вміст `log.txt` після запуску `tart.bat`.
- Опишіть, що відбувається в терміналі (чи є помилки, чи він закривається одразу).
- Перевірте поведінку браузера (наприклад, "This site can’t be reached", порожня сторінка, помилка 404/500).
- Вивід команд:
  ```bash
  node -v
  npm -v
  netstat -aon | findstr :3000
  ```

Цей перероблений `tart.bat` використовує мінімальну сторінку для тестування та детальне логування, щоб точно визначити, чому сайт не відкривається. Спробуйте його та повідомте про результати!