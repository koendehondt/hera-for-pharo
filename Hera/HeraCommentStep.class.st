Class {
	#name : 'HeraCommentStep',
	#superclass : 'HeraStep',
	#instVars : [
		'text'
	],
	#category : 'Hera-Script elements',
	#package : 'Hera',
	#tag : 'Script elements'
}

{ #category : 'comparing' }
HeraCommentStep >> = other [

	^ self class = other class and: [ self text = other text ]
]

{ #category : 'visiting' }
HeraCommentStep >> accept: visitor [

	visitor visitCommentStep: self
]

{ #category : 'converting' }
HeraCommentStep >> asStepWithResolvedParameters: parametersAndValues [
	"Text between angle brackets in a comment is not a parameter."

	^ self
]

{ #category : 'testing' }
HeraCommentStep >> isComment [

	^ true
]

{ #category : 'accessing' }
HeraCommentStep >> keyword [

	^ '#'
]

{ #category : 'printing' }
HeraCommentStep >> printOn: aStream [

	aStream
		nextPutAll: self keyword;
		space;
		nextPutAll: self text
]

{ #category : 'accessing' }
HeraCommentStep >> text [

	^ text
]

{ #category : 'accessing' }
HeraCommentStep >> text: aString [

	text := aString
]
