Class {
	#name : 'HeraScenarioTitleFilter',
	#superclass : 'HeraFilter',
	#instVars : [
		'title'
	],
	#category : 'Hera-Running',
	#package : 'Hera',
	#tag : 'Running'
}

{ #category : 'filtering' }
HeraScenarioTitleFilter >> selects: aFilterable [
	"The title of a scenario outline selects the scenarios for all its examples."

	(aFilterable isMemberOf: HeraScenario) ifFalse: [ ^ true ].
	^ aFilterable title = title or: [ aFilterable outlineTitle = title ]
]

{ #category : 'accessing' }
HeraScenarioTitleFilter >> title: aString [

	title := aString
]
