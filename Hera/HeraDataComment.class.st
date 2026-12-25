"
I am a comment between the rows of a data table or the items of a data tree. I am not part of the data.
"
Class {
	#name : 'HeraDataComment',
	#superclass : 'Object',
	#instVars : [
		'text'
	],
	#category : 'Hera-Core',
	#package : 'Hera',
	#tag : 'Core'
}

{ #category : 'comparing' }
HeraDataComment >> = other [

	^ self class = other class and: [ self text = other text ]
]

{ #category : 'comparing' }
HeraDataComment >> hash [

	^ self text hash
]

{ #category : 'testing' }
HeraDataComment >> isHeraDataComment [

	^ true
]

{ #category : 'printing' }
HeraDataComment >> printOn: aStream [

	aStream
		nextPutAll: '# ';
		nextPutAll: self text
]

{ #category : 'accessing' }
HeraDataComment >> text [

	^ text
]

{ #category : 'accessing' }
HeraDataComment >> text: aString [

	text := aString
]
