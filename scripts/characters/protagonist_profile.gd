extends Resource
class_name ProtagonistProfile

## Data-only identity record. Names and personal backstories remain placeholders
## until the Product Owner approves the original story characters.

@export var character_id: String = ""
@export var display_title: String = ""
@export var home_region: String = ""
@export var cultural_identity: String = ""
@export var story_status: String = "locked"
@export var appearance_preset: String = "placeholder"
