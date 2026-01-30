import { useEffect, useRef } from "react";
import HelpIcon from "../../../assets/Help.svg";
import PauseIcon from "../../../assets/Pause.svg";
import ReplayIcon from "../../../assets/Replay.svg";
import ScoreBar from "../../../assets/UI-Counter-BG.svg";
import HighScoreBar from "../../../assets/high-score.svg";
import LevelTile from "../../../assets/Level Tile.svg";
import TimeBar from "../../../assets/time-bar.svg";
import ProgressBar from "../../../assets/progress-bar.svg";

interface GameConfig {
  totalRounds: number;
  gridSize: number;
  timeLimit: number;
  score: number;
  backgroundImage: string;
}

interface GameCanvasProps {
  config: GameConfig;
}

const GameCanvas: React.FC<GameCanvasProps> = ({ config }) => {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
  
    const ctx = canvas.getContext("2d");
    if (!ctx) return;
  
    const loadImage = (src: string): Promise<HTMLImageElement> => {
      return new Promise((resolve, reject) => {
        const img = new Image();
        img.src = src;
        img.onload = () => resolve(img);
        img.onerror = reject;
      });
    };
  
    const loadAndDraw = async () => {
      try {
        const [
          backgroundImage,
          replayImg,
          helpImg,
          pauseImg,
          scoreBarImg,
          highScoreBarImg,
          progressBarImg,
          cardImg,
        ] = await Promise.all([
          loadImage(config.backgroundImage),
          loadImage(ReplayIcon),
          loadImage(HelpIcon),
          loadImage(PauseIcon),
          loadImage(ScoreBar),
          loadImage(HighScoreBar),
          loadImage(ProgressBar),
          loadImage(LevelTile), // preload grid tile
          loadImage(TimeBar),   // preload timer bar
        ]);
    
        ctx.drawImage(backgroundImage, 0, 0, canvas.width, canvas.height);
    
        ctx.fillStyle = "rgba(0, 0, 0, 0.5)";
        ctx.fillRect(0, 0, canvas.width, canvas.height);
    
        drawGameUI(
          ctx,
          config,
          canvas.width,
          canvas.height,
          replayImg,
          helpImg,
          pauseImg,
          scoreBarImg,
          highScoreBarImg,
          progressBarImg,
          cardImg,
        );
      } catch (error) {
        console.error("Failed to load images for GameCanvas:", error);
      }
    };
    
  
    loadAndDraw();
  }, [config]);
  

  return (
    <div className="flex justify-center items-center">
      <div className="rounded-[2rem] p-2 bg-black shadow-2xl border-4 border-gray-700 md:w-2/3">
        <canvas
          ref={canvasRef}
          className="rounded-[1rem] w-full"
          width={700}
          height={500}
        />
      </div>
    </div>
  );
};

function drawGameUI(
  ctx: CanvasRenderingContext2D,
  config: GameConfig,
  canvasWidth: number,
  canvasHeight: number,
  replayImg: HTMLImageElement,
  helpImg: HTMLImageElement,
  pauseImg: HTMLImageElement,
  scoreBarImg: HTMLImageElement,
  highScoreBarImg: HTMLImageElement,
  progressBarImg: HTMLImageElement,
  cardImg: HTMLImageElement,
) {
  const { gridSize, timeLimit, totalRounds } = config;
  const currentRound = Math.min(1, totalRounds);
  const maxRounds = totalRounds;

  const topPadding = 20;
  const buttonSize = 40;
  const spacing = 12;

  // --- Right Buttons ---
  const btnX = canvasWidth - buttonSize - 20;
  const btnY = topPadding;
  const barY = btnY + buttonSize - 20; 

  ctx.drawImage(pauseImg, btnX, btnY, buttonSize, buttonSize);
  ctx.drawImage(
    helpImg,
    btnX - (buttonSize + spacing),
    btnY,
    buttonSize,
    buttonSize
  );
  ctx.drawImage(
    replayImg,
    btnX - 2 * (buttonSize + spacing),
    btnY,
    buttonSize,
    buttonSize
  );


  const progressBarWidth = 200;
  const progressBarHeight = 20;
  const centerX = canvasWidth / 2;
  const barX = centerX - progressBarWidth / 2;
  // const barY = btnY + buttonSize - 20; 

  // Level Text above
  ctx.fillStyle = "#fff";
  ctx.font = "bold 24px Arial";
  ctx.textAlign = "center";
  ctx.fillText("Level 1", centerX, barY - 20);

  // Draw progress bar image
  ctx.drawImage(
    progressBarImg,
    barX,
    barY,
    progressBarWidth,
    progressBarHeight
  );

  // Draw progress text in center of image
  ctx.fillStyle = "#000";
  ctx.font = "bold 20px Arial";
  ctx.fillText(
    `${currentRound} / ${maxRounds}`,
    centerX,
    barY + progressBarHeight / 3 + 6
  );

  // --- Score Bar inside Canvas ---
  const scoreBarWidth = 80;
  const scoreBarHeight = 30;
  const scoreBarX = 20; // X position of the first score bar
  const scoreBarY = 30; // Y position for both score bars

  // Draw Score Bar
  ctx.drawImage(
    scoreBarImg,
    scoreBarX,
    scoreBarY,
    scoreBarWidth,
    scoreBarHeight
  );

  // Draw High Score Bar next to the Score Bar
  const highScoreBarX = scoreBarX + scoreBarWidth + 20; // Add space between the bars
  ctx.drawImage(
    highScoreBarImg,
    highScoreBarX,
    scoreBarY - 2,
    scoreBarWidth + 20,
    scoreBarHeight + 5
  );

  // --- Grid ---
  const cols = Math.ceil(Math.sqrt(gridSize));
  const boxSize = 60;
  const spacingGrid = 10;
  const startXGrid = (canvasWidth - cols * (boxSize + spacingGrid)) / 2;
  const startYGrid = barY + buttonSize + 30;

  const characters = [
    "ㄱ",
    "ㄲ",
    "ㄴ",
    "ㄷ",
    "ㄸ",
    "ㄹ",
    "ㅁ",
    "ㅂ",
    "ㅃ",
    "ㅅ",
    "ㅆ",
    "ㅇ",
    "ㅈ",
    "ㅉ",
    "ㅊ",
    "ㅋ",
    "ㅌ",
    "ㅍ",
    "ㅎ",
    "ㅏ",
    "ㅐ",
    "ㅑ",
    "ㅒ",
    "ㅓ",
    "ㅔ",
    "ㅗ",
    "ㅘ",
    "ㅙ",
    "ㅚ",
    "ㅛ",
    "ㅜ",
    "ㅝ",
    "ㅞ",
    "ㅟ",
    "ㅠ",
    "ㅡ",
    "ㅢ",
    "ㅣ",
    "ㅕ",
    "ㅖ",
  ];

  for (let i = 0; i < gridSize; i++) {
    const col = i % cols;
    const row = Math.floor(i / cols);
    const x = startXGrid + col * (boxSize + spacingGrid);
    const y = startYGrid + row * (boxSize + spacingGrid);
    const letter = characters[i % characters.length];
    drawStyledTile(ctx, x, y, boxSize, letter, cardImg);
  }
  

  // --- Timer Circle ---
  const iconSize = 80; // Circle diameter
  const timerText = `0:${timeLimit.toString().padStart(2, "0")}`;

  // Set styles
  ctx.font = `bold 24px Arial`;
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";

  const circleX = canvasWidth - iconSize - 30;
  const circleY = canvasHeight - iconSize - 30;
  const radius = iconSize / 2;

  // Draw circle border
  ctx.beginPath();
  ctx.arc(circleX + radius, circleY + radius, radius, 0, Math.PI * 2);
  ctx.strokeStyle = "#ffffff";
  ctx.lineWidth = 4;
  ctx.stroke();
  ctx.closePath();

  // Draw the timer text inside the circle
  ctx.fillStyle = "#ffffff";
  ctx.fillText(timerText, circleX + radius, circleY + radius + 1);

}

function drawStyledTile(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  size: number,
  text: string,
  cardImg: HTMLImageElement
) {
  const radius = 10;
  const shadowOffsetY = 3.95;

  const borderGradient = ctx.createLinearGradient(x, y, x, y + size);
  borderGradient.addColorStop(0, "#310144");
  borderGradient.addColorStop(1, "#310144");

  ctx.save();
  ctx.fillStyle = borderGradient;
  drawRoundedRect(ctx, x, y + shadowOffsetY, size, size, radius);
  ctx.fill();
  ctx.restore();

  // Draw the card background image inside the tile
  ctx.save();
  ctx.beginPath();
  drawRoundedRect(ctx, x, y, size, size, radius);
  ctx.clip(); // Clips the image to the rounded rectangle

  ctx.drawImage(cardImg, x, y, size, size);
  ctx.restore();

  // Optional: If you want to add a highlight over the image
  ctx.save();
  const highlight = ctx.createLinearGradient(x, y, x, y + size / 2.2);
  highlight.addColorStop(0, "rgba(255,255,255,0.35)");
  highlight.addColorStop(1, "rgba(255,255,255,0)");
  ctx.fillStyle = highlight;
  drawRoundedRect(ctx, x + 2, y + 2, size - 4, size / 2.5, radius / 1.5);
  ctx.fill();
  ctx.restore();

  // Draw the letter on top of the image
  ctx.fillStyle = "white";
  ctx.font = `${size / 1.5}px Arial Black`;
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
  ctx.fillText(text, x + size / 2, y + size / 2 + 4);
}

// 📦 Rounded Rect Helper
function drawRoundedRect(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  width: number,
  height: number,
  radius: number
) {
  ctx.beginPath();
  ctx.moveTo(x + radius, y);
  ctx.lineTo(x + width - radius, y);
  ctx.quadraticCurveTo(x + width, y, x + width, y + radius);
  ctx.lineTo(x + width, y + height - radius);
  ctx.quadraticCurveTo(x + width, y + height, x + width - radius, y + height);
  ctx.lineTo(x + radius, y + height);
  ctx.quadraticCurveTo(x, y + height, x, y + height - radius);
  ctx.lineTo(x, y + radius);
  ctx.quadraticCurveTo(x, y, x + radius, y);
  ctx.closePath();
}

export default GameCanvas;
