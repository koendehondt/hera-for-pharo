Class {
	#name : 'HeraStructuredData',
	#superclass : 'Object',
	#instVars : [
		'elements'
	],
	#category : 'Hera-Core',
	#package : 'Hera',
	#tag : 'Core'
}

{ #category : 'converting' }
HeraStructuredData >> asStepArgument [

	self subclassResponsibility
]

{ #category : 'accessing' }
HeraStructuredData >> elements [
	"Answer the rows or items, including the comments between them."

	^ elements
]

{ #category : 'testing' }
HeraStructuredData >> hasParameters [

	^ self parameters isNotEmpty
]

{ #category : 'accessing' }
HeraStructuredData >> parameters [

	self subclassResponsibility
]

{ #category : 'printing' }
HeraStructuredData >> printFormattedOn: aStream indentation: aNumberOfTabs [

	self subclassResponsibility
]

{ #category : 'private' }
HeraStructuredData >> withoutComments: aCollection [

	^ aCollection reject: [ :each | each isHeraDataComment ]
]
