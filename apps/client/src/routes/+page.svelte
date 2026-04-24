<script lang="ts">
  import { onMount } from 'svelte'

  let count = 0
  let mounted = false
  let showParticles = true

  onMount(() => {
    mounted = true
  })

  // パーティクルの生成
  const particles = Array.from({ length: 50 }, (_, i) => ({
    id: i,
    x: Math.random() * 100,
    y: Math.random() * 100,
    size: Math.random() * 10 + 5,
    duration: Math.random() * 3 + 2,
    delay: Math.random() * 2,
    color: ['#ff6b6b', '#4ecdc4', '#ffe66d', '#95e1d3', '#f38181', '#aa96da', '#fcbad3'][Math.floor(Math.random() * 7)]
  }))
</script>

<div class="container" class:mounted>
  <!-- パーティクル背景 -->
  {#if showParticles}
    <div class="particles">
      {#each particles as particle}
        <div
          class="particle"
          style="
            left: {particle.x}%;
            top: {particle.y}%;
            width: {particle.size}px;
            height: {particle.size}px;
            background: {particle.color};
            animation-duration: {particle.duration}s;
            animation-delay: {particle.delay}s;
          "
        />
      {/each}
    </div>
  {/if}

  <!-- アニメーション背景グラデーション -->
  <div class="animated-bg"></div>

  <!-- ヘッダーセクション -->
  <header class="d-flex flex-column items-center text-center py-xl header-section">
    <div class="sparkle-container">
      <span class="sparkle">✨</span>
      <span class="sparkle">🌟</span>
      <span class="sparkle">💫</span>
    </div>
    <h1 class="title fs-4xl fw-bold mb-md">
      <span class="letter" style="--delay: 0">W</span>
      <span class="letter" style="--delay: 1">e</span>
      <span class="letter" style="--delay: 2">l</span>
      <span class="letter" style="--delay: 3">c</span>
      <span class="letter" style="--delay: 4">o</span>
      <span class="letter" style="--delay: 5">m</span>
      <span class="letter" style="--delay: 6">e</span>
      <span class="letter space" style="--delay: 7">&nbsp;</span>
      <span class="letter" style="--delay: 8">t</span>
      <span class="letter" style="--delay: 9">o</span>
      <span class="letter space" style="--delay: 10">&nbsp;</span>
      <span class="letter" style="--delay: 11">y</span>
      <span class="letter" style="--delay: 12">o</span>
      <span class="letter" style="--delay: 13">u</span>
      <span class="letter" style="--delay: 14">r</span>
      <span class="letter space" style="--delay: 15">&nbsp;</span>
      <span class="letter" style="--delay: 16">l</span>
      <span class="letter" style="--delay: 17">i</span>
      <span class="letter" style="--delay: 18">b</span>
      <span class="letter" style="--delay: 19">r</span>
      <span class="letter" style="--delay: 20">a</span>
      <span class="letter" style="--delay: 21">r</span>
      <span class="letter" style="--delay: 22">y</span>
      <span class="letter space" style="--delay: 23">&nbsp;</span>
      <span class="letter" style="--delay: 24">p</span>
      <span class="letter" style="--delay: 25">r</span>
      <span class="letter" style="--delay: 26">o</span>
      <span class="letter" style="--delay: 27">j</span>
      <span class="letter" style="--delay: 28">e</span>
      <span class="letter" style="--delay: 29">c</span>
      <span class="letter" style="--delay: 30">t</span>
      <span class="letter" style="--delay: 31">!</span>
    </h1>
    <p class="subtitle fs-lg lh-md">
      Create your package using @sveltejs/package and preview/showcase your work with SvelteKit
    </p>
    <div class="floating-emojis">
      <span class="emoji">🚀</span>
      <span class="emoji">🎨</span>
      <span class="emoji">⚡</span>
      <span class="emoji">🔥</span>
      <span class="emoji">💎</span>
    </div>
  </header>

  <!-- カードグリッド -->
  <section class="d-grid grid-cols-1 g-lg cards">
    <!-- カード1: ドキュメント -->
    <div class="card card-1 bg-background border rounded-lg p-lg">
      <div class="card-glow"></div>
      <div class="card-icon">📚</div>
      <h2 class="fs-xl fw-bold text-heading mb-sm">Documentation</h2>
      <p class="text-body lh-md mb-md">
        Visit the official SvelteKit documentation to learn more.
      </p>
      <a href="https://svelte.dev/docs/kit" class="btn rainbow-btn px-md py-sm rounded-md">
        Read Docs 📖
      </a>
    </div>

    <!-- カード2: カウンター（インタラクティブテスト） -->
    <div class="card card-2 bg-background border rounded-lg p-lg">
      <div class="card-glow"></div>
      <div class="card-icon">🎮</div>
      <h2 class="fs-xl fw-bold text-heading mb-sm">Counter Test</h2>
      <p class="text-body lh-md mb-md">
        Test interactivity with a simple counter:
        <span class="counter-value">{count}</span>
      </p>
      <div class="d-flex g-sm">
        <button class="btn neon-btn neon-pink px-md py-sm rounded-md" on:click={() => count--}>
          ➖ Minus
        </button>
        <button class="btn neon-btn neon-cyan px-md py-sm rounded-md" on:click={() => count++}>
          ➕ Plus
        </button>
      </div>
    </div>

    <!-- カード3: ボーダーテスト -->
    <div class="card card-3 border-left-xl bg-background p-lg">
      <div class="card-glow"></div>
      <div class="card-icon">🎯</div>
      <h2 class="fs-xl fw-bold text-heading mb-sm">Border Accent</h2>
      <p class="text-muted lh-md">
        This card uses a left accent border with animated gradient.
      </p>
    </div>
  </section>

  <!-- レスポンシブテスト -->
  <section class="responsive-test mt-xl p-lg bg-background border rounded-xl">
    <h2 class="fs-2xl fw-bold text-center mb-lg rainbow-text">Responsive Layout Test</h2>
    <div class="d-flex flex-column g-md responsive-boxes">
      <div class="flex-1 box box-1 text-background p-md rounded-md text-center">
        <span class="box-emoji">🔴</span> Box 1
      </div>
      <div class="flex-1 box box-2 text-background p-md rounded-md text-center">
        <span class="box-emoji">🟢</span> Box 2
      </div>
      <div class="flex-1 box box-3 text-background p-md rounded-md text-center">
        <span class="box-emoji">🔵</span> Box 3
      </div>
    </div>
  </section>

  <!-- フッター -->
  <footer class="footer mt-xl text-center">
    <p class="wave-text">
      <span style="--i:1">M</span>
      <span style="--i:2">a</span>
      <span style="--i:3">d</span>
      <span style="--i:4">e</span>
      <span style="--i:5">&nbsp;</span>
      <span style="--i:6">w</span>
      <span style="--i:7">i</span>
      <span style="--i:8">t</span>
      <span style="--i:9">h</span>
      <span style="--i:10">&nbsp;</span>
      <span style="--i:11">❤</span>
      <span style="--i:12">️</span>
    </p>
  </footer>
</div>

<style lang="scss">
  .container {
    max-width: 900px;
    margin: 0 auto;
    padding: 25px;
    position: relative;
    overflow: hidden;
    min-height: 100vh;
  }

  // アニメーション背景
  .animated-bg {
    position: fixed;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: linear-gradient(-45deg, #ee7752, #e73c7e, #23a6d5, #23d5ab);
    background-size: 400% 400%;
    animation: gradientShift 15s ease infinite;
    z-index: -2;
    opacity: 0.1;
  }

  @keyframes gradientShift {
    0% { background-position: 0% 50%; }
    50% { background-position: 100% 50%; }
    100% { background-position: 0% 50%; }
  }

  // パーティクル
  .particles {
    position: fixed;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    pointer-events: none;
    z-index: -1;
    overflow: hidden;
  }

  .particle {
    position: absolute;
    border-radius: 50%;
    animation: float 3s ease-in-out infinite;
    opacity: 0.6;
  }

  @keyframes float {
    0%, 100% {
      transform: translateY(0) rotate(0deg) scale(1);
      opacity: 0.6;
    }
    50% {
      transform: translateY(-20px) rotate(180deg) scale(1.2);
      opacity: 1;
    }
  }

  // ヘッダーセクション
  .header-section {
    animation: fadeInDown 1s ease-out;
  }

  @keyframes fadeInDown {
    from {
      opacity: 0;
      transform: translateY(-50px);
    }
    to {
      opacity: 1;
      transform: translateY(0);
    }
  }

  // スパークル
  .sparkle-container {
    display: flex;
    gap: 20px;
    margin-bottom: 20px;
  }

  .sparkle {
    font-size: 2rem;
    animation: sparkle 1.5s ease-in-out infinite;
  }

  .sparkle:nth-child(2) { animation-delay: 0.3s; }
  .sparkle:nth-child(3) { animation-delay: 0.6s; }

  @keyframes sparkle {
    0%, 100% {
      transform: scale(1) rotate(0deg);
      opacity: 1;
    }
    50% {
      transform: scale(1.3) rotate(180deg);
      opacity: 0.7;
    }
  }

  // タイトルレター
  .title {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 2px;
  }

  .letter {
    display: inline-block;
    animation: bounceIn 0.5s ease-out forwards, rainbow 3s linear infinite;
    animation-delay: calc(var(--delay) * 0.05s), calc(var(--delay) * 0.1s);
    opacity: 0;
    background: linear-gradient(90deg, #ff6b6b, #4ecdc4, #ffe66d, #95e1d3, #f38181);
    background-size: 500% 100%;
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
  }

  .letter.space {
    width: 0.3em;
  }

  @keyframes bounceIn {
    0% {
      opacity: 0;
      transform: scale(0) translateY(-100px);
    }
    60% {
      opacity: 1;
      transform: scale(1.2) translateY(10px);
    }
    100% {
      opacity: 1;
      transform: scale(1) translateY(0);
    }
  }

  @keyframes rainbow {
    0% { background-position: 0% 50%; }
    100% { background-position: 500% 50%; }
  }

  // サブタイトル
  .subtitle {
    color: #666;
    animation: fadeIn 1s ease-out 1s forwards;
    opacity: 0;
  }

  @keyframes fadeIn {
    to { opacity: 1; }
  }

  // フローティング絵文字
  .floating-emojis {
    display: flex;
    gap: 15px;
    margin-top: 20px;
  }

  .emoji {
    font-size: 2rem;
    animation: bounce 2s ease-in-out infinite;
  }

  .emoji:nth-child(1) { animation-delay: 0s; }
  .emoji:nth-child(2) { animation-delay: 0.2s; }
  .emoji:nth-child(3) { animation-delay: 0.4s; }
  .emoji:nth-child(4) { animation-delay: 0.6s; }
  .emoji:nth-child(5) { animation-delay: 0.8s; }

  @keyframes bounce {
    0%, 100% { transform: translateY(0); }
    50% { transform: translateY(-15px); }
  }

  // カード
  .cards {
    @include mediaquery.mq(md) {
      grid-template-columns: repeat(2, 1fr);
    }

    @include mediaquery.mq(lg) {
      grid-template-columns: repeat(3, 1fr);
    }
  }

  .card {
    position: relative;
    overflow: hidden;
    transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
    animation: slideInUp 0.8s ease-out forwards;
    opacity: 0;

    &:hover {
      transform: translateY(-10px) scale(1.02) rotateX(5deg);
      box-shadow:
        0 20px 40px rgba(0, 0, 0, 0.2),
        0 0 30px rgba(78, 205, 196, 0.3);
    }

    &:hover .card-glow {
      opacity: 1;
    }

    &:hover .card-icon {
      transform: scale(1.3) rotate(360deg);
    }
  }

  .card-1 { animation-delay: 0.2s; }
  .card-2 { animation-delay: 0.4s; }
  .card-3 { animation-delay: 0.6s; }

  @keyframes slideInUp {
    from {
      opacity: 0;
      transform: translateY(50px) rotateX(-10deg);
    }
    to {
      opacity: 1;
      transform: translateY(0) rotateX(0);
    }
  }

  .card-glow {
    position: absolute;
    top: -50%;
    left: -50%;
    width: 200%;
    height: 200%;
    background: conic-gradient(
      transparent,
      rgba(255, 107, 107, 0.3),
      transparent,
      rgba(78, 205, 196, 0.3),
      transparent,
      rgba(255, 230, 109, 0.3),
      transparent
    );
    animation: rotate 4s linear infinite;
    opacity: 0;
    transition: opacity 0.3s;
  }

  @keyframes rotate {
    from { transform: rotate(0deg); }
    to { transform: rotate(360deg); }
  }

  .card-icon {
    font-size: 3rem;
    margin-bottom: 15px;
    transition: transform 0.5s cubic-bezier(0.175, 0.885, 0.32, 1.275);
  }

  // カード3のアニメーションボーダー
  .card-3 {
    border-left: 5px solid transparent;
    background-image:
      linear-gradient(white, white),
      linear-gradient(180deg, #ff6b6b, #4ecdc4, #ffe66d, #ff6b6b);
    background-origin: border-box;
    background-clip: padding-box, border-box;
    animation: slideInUp 0.8s ease-out forwards, borderGlow 3s linear infinite;
  }

  @keyframes borderGlow {
    0%, 100% {
      background-image:
        linear-gradient(white, white),
        linear-gradient(180deg, #ff6b6b, #4ecdc4, #ffe66d, #ff6b6b);
    }
    33% {
      background-image:
        linear-gradient(white, white),
        linear-gradient(180deg, #4ecdc4, #ffe66d, #ff6b6b, #4ecdc4);
    }
    66% {
      background-image:
        linear-gradient(white, white),
        linear-gradient(180deg, #ffe66d, #ff6b6b, #4ecdc4, #ffe66d);
    }
  }

  // カウンター値
  .counter-value {
    font-size: 2rem;
    font-weight: bold;
    background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
    animation: pulse 0.5s ease-in-out;
    display: inline-block;
  }

  @keyframes pulse {
    0%, 100% { transform: scale(1); }
    50% { transform: scale(1.3); }
  }

  // ボタン
  .btn {
    display: inline-block;
    text-decoration: none;
    border: none;
    cursor: pointer;
    font-weight: bold;
    transition: all 0.3s ease;
    position: relative;
    overflow: hidden;

    &::before {
      content: '';
      position: absolute;
      top: 0;
      left: -100%;
      width: 100%;
      height: 100%;
      background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.4), transparent);
      transition: left 0.5s;
    }

    &:hover::before {
      left: 100%;
    }
  }

  .rainbow-btn {
    background: linear-gradient(90deg, #ff6b6b, #4ecdc4, #ffe66d, #ff6b6b);
    background-size: 300% 100%;
    color: white;
    animation: rainbowBg 3s linear infinite;

    &:hover {
      transform: scale(1.1);
      box-shadow: 0 5px 20px rgba(78, 205, 196, 0.5);
    }
  }

  @keyframes rainbowBg {
    0% { background-position: 0% 50%; }
    100% { background-position: 300% 50%; }
  }

  .neon-btn {
    color: white;
    text-shadow: 0 0 5px currentColor;
    transition: all 0.3s;

    &:hover {
      transform: scale(1.1);
    }
  }

  .neon-pink {
    background: #ff6b6b;
    box-shadow: 0 0 10px #ff6b6b, 0 0 20px #ff6b6b;

    &:hover {
      box-shadow: 0 0 20px #ff6b6b, 0 0 40px #ff6b6b, 0 0 60px #ff6b6b;
    }
  }

  .neon-cyan {
    background: #4ecdc4;
    box-shadow: 0 0 10px #4ecdc4, 0 0 20px #4ecdc4;

    &:hover {
      box-shadow: 0 0 20px #4ecdc4, 0 0 40px #4ecdc4, 0 0 60px #4ecdc4;
    }
  }

  // レスポンシブセクション
  .responsive-test {
    animation: fadeInUp 1s ease-out 1s forwards;
    opacity: 0;
    background: linear-gradient(135deg, rgba(255, 255, 255, 0.9), rgba(255, 255, 255, 0.7));
    backdrop-filter: blur(10px);
  }

  @keyframes fadeInUp {
    from {
      opacity: 0;
      transform: translateY(30px);
    }
    to {
      opacity: 1;
      transform: translateY(0);
    }
  }

  .rainbow-text {
    background: linear-gradient(90deg, #ff6b6b, #4ecdc4, #ffe66d, #95e1d3, #f38181);
    background-size: 500% 100%;
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
    animation: rainbow 3s linear infinite;
  }

  .responsive-boxes {
    @include mediaquery.mq(md) {
      flex-direction: row;
    }
  }

  .box {
    font-weight: bold;
    transition: all 0.3s ease;
    position: relative;
    overflow: hidden;

    &::after {
      content: '';
      position: absolute;
      top: 50%;
      left: 50%;
      width: 0;
      height: 0;
      background: rgba(255, 255, 255, 0.3);
      border-radius: 50%;
      transition: all 0.5s;
      transform: translate(-50%, -50%);
    }

    &:hover::after {
      width: 300%;
      height: 300%;
    }

    &:hover {
      transform: scale(1.05);
    }
  }

  .box-1 {
    background: linear-gradient(135deg, #ff6b6b, #ff8e8e);
    animation: slideInLeft 0.8s ease-out 1.2s forwards;
    opacity: 0;
  }

  .box-2 {
    background: linear-gradient(135deg, #4ecdc4, #7ee8e2);
    animation: slideInLeft 0.8s ease-out 1.4s forwards;
    opacity: 0;
  }

  .box-3 {
    background: linear-gradient(135deg, #667eea, #9089fc);
    animation: slideInLeft 0.8s ease-out 1.6s forwards;
    opacity: 0;
  }

  @keyframes slideInLeft {
    from {
      opacity: 0;
      transform: translateX(-50px);
    }
    to {
      opacity: 1;
      transform: translateX(0);
    }
  }

  .box-emoji {
    display: inline-block;
    animation: spin 2s linear infinite;
  }

  @keyframes spin {
    from { transform: rotate(0deg); }
    to { transform: rotate(360deg); }
  }

  // フッター
  .footer {
    animation: fadeIn 1s ease-out 2s forwards;
    opacity: 0;
  }

  .wave-text {
    display: flex;
    justify-content: center;
    gap: 3px;
    font-size: 1.5rem;
  }

  .wave-text span {
    display: inline-block;
    animation: wave 1.5s ease-in-out infinite;
    animation-delay: calc(var(--i) * 0.1s);
  }

  @keyframes wave {
    0%, 100% {
      transform: translateY(0);
    }
    50% {
      transform: translateY(-10px);
    }
  }

  // マウント時のトランジション
  .container.mounted {
    animation: containerFadeIn 0.5s ease-out;
  }

  @keyframes containerFadeIn {
    from { opacity: 0; }
    to { opacity: 1; }
  }
</style>
