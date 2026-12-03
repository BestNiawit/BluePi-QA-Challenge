"""Prints a Markdown summary of a Robot output.xml for the GitHub job summary.

    python tooling/scripts/ci_summary.py results/output.xml >> "$GITHUB_STEP_SUMMARY"
"""
import sys

from robot.api import ExecutionResult


def main(path: str) -> None:
    result = ExecutionResult(path)
    total = result.statistics.total
    print("## Robot Framework results\n")
    print("| Passed | Failed | Skipped |")
    print("|---|---|---|")
    print(f"| {total.passed} | {total.failed} | {total.skipped} |\n")

    rows = []
    for test in _all_tests(result.suite):
        if test.status != "PASS":
            lines = [line for line in test.message.splitlines() if line.strip()]
            # For known issues Robot puts the real error after "Original failure:".
            if "Original failure:" in lines:
                lines = lines[lines.index("Original failure:") + 1:]
            message = lines[0][:120].replace("|", "\\|") if lines else ""
            rows.append(f"| {test.status} | {test.name} | {message} |")
    if rows:
        print("| Status | Test | Message |")
        print("|---|---|---|")
        print("\n".join(rows))


def _all_tests(suite):
    yield from suite.tests
    for child in suite.suites:
        yield from _all_tests(child)


if __name__ == "__main__":
    main(sys.argv[1])
