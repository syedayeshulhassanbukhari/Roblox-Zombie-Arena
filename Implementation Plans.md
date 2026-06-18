Physical Zombies and Pathfinding Implementation Plan
This plan outlines the steps to replace our wave simulation with actual physical zombies that spawn into the map, detect the player, and use Pathfinding to chase them.

User Review Required
IMPORTANT

Since we are coding outside of Studio, we cannot generate physical BaseParts or Rigs directly through text without a plugin. You will need to manually spawn a standard Rig (Dummy) in Roblox Studio and place it inside ServerStorage with the name ZombieTemplate so our scripts have a model to clone. Does this sound good?

Proposed Changes
1. Zombie AI Module
We will create a new module to handle the pathfinding and behavior of a single zombie.

[NEW] 
ZombieAI.lua
Implement PathfindingService to navigate around obstacles.
Create a loop that recalculates the path to the nearest player every 1-2 seconds.
Move the zombie using Humanoid:MoveTo().
Check distance to the player to trigger an attack (Attack logic will be a placeholder print statement until we implement the Player Health system).
Handle the zombie returning to idle if no player is in the 100-stud detection range.
2. Updating the Zombie Manager
We will remove the current simulation and replace it with actual cloning and spawning logic.

[MODIFY] 
ZombieManager.lua
Remove the task.wait() simulated death loop.
Fetch ServerStorage.ZombieTemplate.
Clone the template for each zombie required in the wave.
Parent the clones to workspace.Zombies (we will create this folder via script).
Attach the ZombieAI logic to each cloned zombie.
Connect to the cloned zombie's Humanoid.Died event to trigger ZombieManager.OnZombieDied().
3. Updating Rojo Configuration
We need to map the new NPC folder so it syncs correctly to Roblox Studio.

[MODIFY] 
default.project.json
Add the mapping for the NPC folder inside ServerScriptService.
Verification Plan
Manual Verification
Open Roblox Studio and insert a standard Rig (R15 or R6) using the Rig Builder.
Rename the rig to ZombieTemplate and drag it into ServerStorage.
Playtest the game.
Verify that when the wave starts, physical zombies spawn in the Workspace.
Verify that the zombies pathfind toward your character.
Kill the zombies using the Studio Explorer (by setting their Humanoid health to 0) to verify that the wave progresses successfully.
