
// The main entry point.
def main(): Unit \ Sys.Env + IO + Sys.Console = {
    let args = Sys.Env.getArgs();
    run 
        // The game state lives in the global region.
        // An entry point cannot have the global heap effects, so we turn them into `IO`.
        unsafe { Read[Global], Write[Global] } as IO {
            match args {
                case Nil => Gui.runWithGui()
                case _ => 
                    let config = Cli.parse(args);
                    runAll(config#gameConfig, config#numRuns)
            }
        }
    with handler Cli.Error {
        def error(msg, _) = Sys.Console.println("Command error: ${msg}")
    }
}

def runAll(config: GameConfig, num: Int32): Unit \ { IO, Sys.Console, Read[Global], Write[Global] } = {
    if (num <= 0) {
        ()
    } else {
        let frames = Simulation.simulate(config);
        let lastFrame = frames |> Vector.get(Vector.length(frames) - 1);
        let westScore = lastFrame#pitch#westScore;
        let eastScore = lastFrame#pitch#eastScore;
        Sys.Console.println("${westScore},${eastScore}");
        runAll(config, num - 1)
    }
}
