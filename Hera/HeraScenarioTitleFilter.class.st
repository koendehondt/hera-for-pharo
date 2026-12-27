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
HeraScenarioTitleFilter >> selects: aScenario [
	"The title of a scenario outline selects the scenarios for all its examples."

	^ aScenario title = title or: [ aScenario outlineTitle = title ]
]

{ #category : 'accessing' }
HeraScenarioTitleFilter >> title: aString [

	title := aString
]
