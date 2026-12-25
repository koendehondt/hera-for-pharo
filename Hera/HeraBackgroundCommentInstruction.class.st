Class {
	#name : 'HeraBackgroundCommentInstruction',
	#superclass : 'HeraCommentInstruction',
	#category : 'Hera-Instructions',
	#package : 'Hera',
	#tag : 'Instructions'
}

{ #category : 'performing' }
HeraBackgroundCommentInstruction >> performFor: aScriptRunner [

	aScriptRunner runBackgroundComment: self comment
]
