"""Regression tests for plugin packaging validation."""

from __future__ import annotations

import runpy
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch


PACKAGING = runpy.run_path(
    str(Path(__file__).resolve().parents[1] / "sync-plugin-packaging.py")
)
FRONTMATTER_ISSUES = PACKAGING["frontmatter_issues"]


class PackagingCheckTests(unittest.TestCase):
    def check_skill(self, skill_md: str, openai_yaml: str | None = None) -> list[str]:
        with tempfile.TemporaryDirectory() as directory:
            skills_dir = Path(directory) / "skills"
            skill_dir = skills_dir / "sample-skill"
            skill_dir.mkdir(parents=True)
            (skill_dir / "SKILL.md").write_text(skill_md, encoding="utf-8")
            if openai_yaml is not None:
                agents_dir = skill_dir / "agents"
                agents_dir.mkdir()
                (agents_dir / "openai.yaml").write_text(openai_yaml, encoding="utf-8")
            with patch.dict(FRONTMATTER_ISSUES.__globals__, SKILLS_DIR=skills_dir):
                return FRONTMATTER_ISSUES()

    def test_matching_implicit_and_explicit_only_policies_pass(self):
        implicit_md = "---\nname: sample-skill\ndescription: Implicit skill.\n---\n"
        implicit_yaml = 'interface:\n  display_name: "Sample"\n'
        self.assertEqual(self.check_skill(implicit_md, implicit_yaml), [])

        explicit_md = (
            "---\nname: sample-skill\ndescription: Explicit skill.\n"
            "disable-model-invocation: true\n---\n"
        )
        explicit_yaml = (
            'interface:\n  display_name: "Sample"\n'
            "policy:\n  allow_implicit_invocation: false\n"
        )
        self.assertEqual(self.check_skill(explicit_md, explicit_yaml), [])

    def test_mismatched_explicit_only_flags_fail(self):
        explicit_md = (
            "---\nname: sample-skill\ndescription: Explicit skill.\n"
            "disable-model-invocation: true\n---\n"
        )
        implicit_yaml = 'interface:\n  display_name: "Sample"\n'
        issues = self.check_skill(explicit_md, implicit_yaml)
        self.assertEqual(len(issues), 1)
        self.assertIn("explicit-only mismatch", issues[0])

        implicit_md = "---\nname: sample-skill\ndescription: Implicit skill.\n---\n"
        explicit_yaml = (
            'interface:\n  display_name: "Sample"\n'
            "policy:\n  allow_implicit_invocation: false\n"
        )
        issues = self.check_skill(implicit_md, explicit_yaml)
        self.assertEqual(len(issues), 1)
        self.assertIn("explicit-only mismatch", issues[0])


if __name__ == "__main__":
    unittest.main()
