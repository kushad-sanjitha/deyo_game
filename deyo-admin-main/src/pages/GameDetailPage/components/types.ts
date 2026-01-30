export interface Config {
    totalRounds: number;
    gridSize: number;
    timeLimit: number;
    // relisteningAllowed: number;
    score: number;
    backgroundImage: string;
  }
  
  export interface LevelData {
    _id: string;
    game: string;
    level: number;
    config: Config;
    createdAt: string;
    updatedAt: string;
    __v: number;
  }