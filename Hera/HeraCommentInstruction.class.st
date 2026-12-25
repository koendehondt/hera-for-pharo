Class {
	#name : 'HeraCommentInstruction',
	#superclass : 'HeraRunInstruction',
	#instVars : [
		'comment'
	],
	#category : 'Hera-Instructions',
	#package : 'Hera',
	#tag : 'Instructions'
}

{ #category : 'instance creation' }
HeraCommentInstruction class >> for: aCommentStep [

	^ self new comment: aCommentStep
]

{ #category : 'comparing' }
HeraCommentInstruction >> = other [

	^ super = other and: [ self comment = other comment ]
]

{ #category : 'testing' }
HeraCommentInstruction >> canBeStepped [

	^ false
]

{ #category : 'accessing' }
HeraCommentInstruction >> comment [

	^ comment
]

{ #category : 'accessing' }
HeraCommentInstruction >> comment: aCommentStep [

	comment := aCommentStep
]

{ #category : 'performing' }
HeraCommentInstruction >> performFor: aScriptRunner [

	aScriptRunner runComment: self comment
]
