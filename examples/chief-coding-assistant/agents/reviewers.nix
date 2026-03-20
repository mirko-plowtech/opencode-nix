# Code reviewer subagents: three parallel review instances
{ config, ... }:

let
  reviewerDescription = "Expert code review specialist. Proactively reviews code for quality, security, and maintainability";
  reviewerPrompt = builtins.readFile ./prompts/code-reviewer.md;
  reviewerPermission = {
    edit = "deny";
    question = "deny";
    bash = "deny";
  };
in
{
  opencode.agent = {
    code-reviewer = {
      description = reviewerDescription;
      mode = "subagent";
      model = config.chief.models.review1;
      prompt = reviewerPrompt;
      permission = reviewerPermission;
    };

    code-reviewer-alonzo = {
      description = reviewerDescription;
      mode = "subagent";
      model = config.chief.models.review2;
      prompt = reviewerPrompt;
      permission = reviewerPermission;
    };

    code-reviewer-ada = {
      description = reviewerDescription;
      mode = "subagent";
      model = config.chief.models.review3;
      prompt = reviewerPrompt;
      permission = reviewerPermission;
    };
  };
}
