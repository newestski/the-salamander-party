class_name RulesListText
extends RichTextLabel

func set_rule_complete_display(complete: bool):
	if complete:
		text.insert(0,"[b]")
	else:
		text.remove_chars("[b]")
