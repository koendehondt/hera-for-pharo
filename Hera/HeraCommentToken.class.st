Class {
	#name : 'HeraCommentToken',
	#superclass : 'HeraTextualToken',
	#category : 'Hera-Parser',
	#package : 'Hera',
	#tag : 'Parser'
}

{ #category : 'testing' }
HeraCommentToken >> isAllowedInBackground [

	^ true
]

{ #category : 'testing' }
HeraCommentToken >> isCommentToken [

	^ true
]
