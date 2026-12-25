Class {
	#name : 'HeraDocString',
	#superclass : 'HeraStructuredData',
	#instVars : [
		'lines'
	],
	#category : 'Hera-Core',
	#package : 'Hera',
	#tag : 'Core'
}

{ #category : 'comparing' }
HeraDocString >> = other [

	^ self class = other class and: [ self lines = other lines ]
]

{ #category : 'converting' }
HeraDocString >> asDocStringWithResolvedParameters: parametersAndValues [
	"Text between angle brackets in a comment is not a parameter."

	| resolvedElements |
	resolvedElements := self elements collect: [ :each |
		each isHeraDataComment
			ifTrue: [ each ]
			ifFalse: [ each heraParameterFormat: parametersAndValues ] ].
	^ self copy lines: resolvedElements
]

{ #category : 'converting' }
HeraDocString >> asStepArgument [

	^ HeraDocStringArgument new docString: self
]

{ #category : 'converting' }
HeraDocString >> asString [

	^ Character cr join: self lines
]

{ #category : 'accessing' }
HeraDocString >> comments [

	^ self elements select: [ :each | each isHeraDataComment ]
]

{ #category : 'comparing' }
HeraDocString >> hash [

	^ self lines hash
]

{ #category : 'accessing' }
HeraDocString >> lines [

	^ lines
]

{ #category : 'accessing' }
HeraDocString >> lines: anArrayOfStringsAndComments [
	"The comments come before the opening triple quotes. A line of the text that starts with a hash is a string, not a comment."

	elements := anArrayOfStringsAndComments.
	lines := self withoutComments: anArrayOfStringsAndComments
]

{ #category : 'accessing' }
HeraDocString >> parameters [

	self lines ifNil: [ ^ Set new ].
	^ self lines inject: Set new into: [ :accu :line |
		accu addAll: (HeraParameterizedString new string: line) parameters; yourself ]
]

{ #category : 'printing' }
HeraDocString >> printFormattedOn: aStream indentation: aNumberOfTabs [

	HeraScriptGenerator new
		stream: aStream;
		indentation: aNumberOfTabs;
		nextPutDocString: self
]

{ #category : 'printing' }
HeraDocString >> printOn: aStream [

	self printFormattedOn: aStream indentation: 0
]

{ #category : 'test api' }
HeraDocString >> string: aString [

	self lines: aString lines
]
