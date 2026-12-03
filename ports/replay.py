"""Replay a captured DefraDB query against the point planner."""
from pathlib import Path
import sys

if not __package__:
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from core.tools.observations import replay_main
from ports.defradb.tests.integration import point_plan


def replay(case, stock, build, *, reduce=None):
    return point_plan.replay(stock, build, case, reduce=reduce)


def main(argv=None):
    return replay_main(replay, argv)


if __name__ == "__main__":
    raise SystemExit(main())
