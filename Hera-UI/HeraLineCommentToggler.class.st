Class {
	#name : 'HeraLineCommentToggler',
	#superclass : 'Object',
	#instVars : [
		'text',
		'selection',
		'start',
		'end',
		'positions',
		'isRemoving'
	],
	#category : 'Hera-UI-Feature Browser',
	#package : 'Hera-UI',
	#tag : 'Feature Browser'
}

{ #category : 'private' }
HeraLineCommentToggler >> computeEdits [
	"Compute the positions at which to add or remove a prefix. Empty lines are ignored, unless there are only empty lines."

	| contentPositions nonEmptyPositions |
	contentPositions := self contentPositions.
	nonEmptyPositions := contentPositions select: [ :each | each <= end and: [ (self isLineEndAt: each) not ] ].
	isRemoving := nonEmptyPositions isNotEmpty and: [ nonEmptyPositions allSatisfy: [ :each | (text at: each) = $# ] ].
	positions := nonEmptyPositions ifEmpty: [ contentPositions ]
]

{ #category : 'private' }
HeraLineCommentToggler >> computeRange [
	"The range covers all lines that are at least partially selected. The end of the last line is not included."

	| lastSelected |
	lastSelected := selection last max: selection first - 1.
	(selection isNotEmpty and: [ self isLineEndAt: lastSelected ]) ifTrue: [ lastSelected := lastSelected - 1 ].
	start := selection first.
	[ start > 1 and: [ (self isLineEndAt: start - 1) not ] ] whileTrue: [ start := start - 1 ].
	end := lastSelected max: start - 1.
	[ end < text size and: [ (self isLineEndAt: end + 1) not ] ] whileTrue: [ end := end + 1 ]
]

{ #category : 'private' }
HeraLineCommentToggler >> contentPositions [
	"Answer the position after the indentation of each line in the range."

	| result position |
	result := OrderedCollection new.
	position := start.
	[
		[ position <= end and: [ self isIndentationAt: position ] ] whileTrue: [ position := position + 1 ].
		result add: position.
		[ position <= end and: [ (self isLineEndAt: position) not ] ] whileTrue: [ position := position + 1 ].
		position <= end ] whileTrue: [ position := position + 1 ].
	^ result
]

{ #category : 'accessing' }
HeraLineCommentToggler >> end [
	"Answer the position of the last character to replace."

	^ end
]

{ #category : 'private' }
HeraLineCommentToggler >> isIndentationAt: aPosition [

	| character |
	character := text at: aPosition.
	^ character = Character tab or: [ character = Character space ]
]

{ #category : 'private' }
HeraLineCommentToggler >> isLineEndAt: aPosition [

	| character |
	character := text at: aPosition.
	^ character = Character cr or: [ character = Character lf ]
]

{ #category : 'private' }
HeraLineCommentToggler >> newPositionOf: aPosition [

	| newPosition |
	newPosition := aPosition.
	positions do: [ :each |
		aPosition >= each ifTrue: [
			newPosition := isRemoving
				ifTrue: [ newPosition - ((self prefixSizeAt: each) min: aPosition - each) ]
				ifFalse: [ newPosition + self prefix size ] ] ].
	^ newPosition
]

{ #category : 'accessing' }
HeraLineCommentToggler >> newSelection [
	"Answer the interval that selects the same characters after the replacement."

	^ (self newPositionOf: selection first) to: (self newPositionOf: (selection last max: selection first - 1) + 1) - 1
]

{ #category : 'accessing' }
HeraLineCommentToggler >> prefix [

	^ '# '
]

{ #category : 'private' }
HeraLineCommentToggler >> prefixSizeAt: aPosition [
	"The space after the hash character is optional."

	^ (aPosition < text size and: [ (text at: aPosition + 1) = Character space ]) ifTrue: [ 2 ] ifFalse: [ 1 ]
]

{ #category : 'accessing' }
HeraLineCommentToggler >> replacement [
	"Answer the new text for the lines between the start and the end."

	| result |
	result := text copyFrom: start to: end.
	positions reverseDo: [ :each | | index |
		index := each - start + 1.
		result := isRemoving
			ifTrue: [ (result copyFrom: 1 to: index - 1) , (result copyFrom: index + (self prefixSizeAt: each) to: result size) ]
			ifFalse: [ (result copyFrom: 1 to: index - 1) , self prefix , (result copyFrom: index to: result size) ] ].
	^ result
]

{ #category : 'accessing' }
HeraLineCommentToggler >> start [
	"Answer the position of the first character to replace."

	^ start
]

{ #category : 'initialization' }
HeraLineCommentToggler >> text: aTextOrString selection: anInterval [
	"An empty selection is an interval from the caret position to the position before it.
	 Copy the text, because a text area changes its text in place while the receiver is still in use."

	text := aTextOrString copy.
	selection := anInterval.
	self computeRange.
	self computeEdits
]
