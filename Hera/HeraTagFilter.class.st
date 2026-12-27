Class {
	#name : 'HeraTagFilter',
	#superclass : 'HeraFilter',
	#instVars : [
		'predicate'
	],
	#category : 'Hera-Running',
	#package : 'Hera',
	#tag : 'Running'
}

{ #category : 'instance creation' }
HeraTagFilter class >> for: tagExpression [

	^ self new tagExpression: tagExpression
]

{ #category : 'filtering' }
HeraTagFilter >> selects: aScenario [

	^ predicate value: aScenario tags asArray , aScenario inheritedTags asArray
]

{ #category : 'accessing' }
HeraTagFilter >> tagExpression: aString [
	"Signal a HeraTagExpressionError when the tag expression is not valid."

	predicate := HeraTagExpressionParser new parse: aString
]
