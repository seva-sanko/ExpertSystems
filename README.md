# ExpertSystems

Coursework on expert systems — two rule-based programs written in CLIPS.

## pizza.clp — Pizza Recommendation System

Helps a customer choose a pizza from the Pizza Mafia menu (30+ items) through a decision tree dialogue.

**Decision criteria (4 levels):**
1. Size — 35–40 cm / 30 cm / 25 cm
2. Crust — thin / thick / cheese-stuffed
3. Filling — meat / seafood / vegetarian
4. Taste profile — spicy / not spicy

The tree has at least 4 levels (not counting the root) and 30+ nodes. Knowledge base sourced from the Pizza Mafia menu as of 04.10.2025.

Sample output pizzas: Биф хот чилли пеппер, С лососем и рукколой, Горыныч, Мясная с грибами, Сырная с цыпленком, Том ям с креветками, 4 сыра, and more.

## dhcp_expert.clp — DHCP Diagnostics System

Diagnoses DHCP connectivity problems via yes/no questions. Based on RFC 2131. Restartable session loop.

## Files

| File | Description |
|------|-------------|
| `pizza.clp` | Pizza recommendation expert system |
| `dhcp_expert.clp` | DHCP troubleshooting expert system |
| `ЭС_Отчет.tex` / `ЭС_Отчет.pdf` | Full LaTeX report |
| `пицца.drawio` / `пицца-2.drawio` | Pizza decision tree diagrams |
| `ЭС.drawio` | DHCP decision tree diagram |
| `pizza_diagramm.png` | Pizza tree overview |

## Run

```bash
clips
CLIPS> (load "pizza.clp")
CLIPS> (reset)
CLIPS> (run)
```
