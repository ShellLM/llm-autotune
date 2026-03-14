import sys
import json
import subprocess

def get_params(prompt):
    judge_prompt = f"""Analyze the following prompt and suggest optimal LLM parameters.
Prompt: "{prompt}"

Categories:
- Creative/Ideation: Wild ideas, poetry, brainstorming. (Temp: 1.0, TopP: 1.0)
- Technical/Coding: Precise code, math, logic. (Temp: 0.1, TopP: 0.1)
- General/Chat: Balanced conversation. (Temp: 0.7, TopP: 1.0)
- Analysis/Extraction: Pulling data, summarizing. (Temp: 0.3, TopP: 1.0)

Return ONLY a JSON object with:
{{
  "category": "string",
  "temperature": float,
  "top_p": float,
  "reasoning": "string"
}}"""

    # Using glm-5-chutes as a fast judge
    try:
        result = subprocess.run(
            ["llm", "-m", "glm-5-chutes", judge_prompt],
            capture_output=True,
            text=True,
            check=True
        )
        content = result.stdout.strip()
        # Basic JSON extraction in case the model adds markdown backticks
        if content.startswith("```json"):
            content = content.split("```json")[1].split("```")[0].strip()
        elif content.startswith("```"):
            content = content.split("```")[1].split("```")[0].strip()
        
        return json.loads(content)
    except Exception as e:
        return {"error": str(e)}

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print(json.dumps({"error": "No prompt provided"}))
        sys.exit(1)
    
    prompt = sys.argv[1]
    print(json.dumps(get_params(prompt), indent=2))
