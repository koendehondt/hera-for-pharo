Class {
	#name : 'HeraDataTree',
	#superclass : 'HeraStructuredData',
	#instVars : [
		'data'
	],
	#category : 'Hera-Core',
	#package : 'Hera',
	#tag : 'Core'
}

{ #category : 'instance creation' }
HeraDataTree class >> from: anArrayOfAssociations [

	^ self new initializeDataFrom: anArrayOfAssociations
]

{ #category : 'comparing' }
HeraDataTree >> = other [

	^ self class = other class and: [ self data = other data ]
]

{ #category : 'converting' }
HeraDataTree >> asDataTreeWithResolvedParameters: parametersAndValues [
	"Text between angle brackets in a comment is not a parameter."

	| resolvedElements |
	resolvedElements := self elements collect: [ :each |
		each isHeraDataComment
			ifTrue: [ each ]
			ifFalse: [ each asTreeItemWithResolvedParameters: parametersAndValues ] ].
	^ self copy data: resolvedElements
]

{ #category : 'converting' }
HeraDataTree >> asStepArgument [

	^ HeraDataTreeArgument new dataTree: self
]

{ #category : 'private' }
HeraDataTree >> collectDataTreeItemsFrom: anArrayOfAssociations [

	| accu |
	accu := OrderedCollection new.
	self collectDataTreeItemsFrom: anArrayOfAssociations level: 1 in: accu.
	^ accu asArray
]

{ #category : 'private' }
HeraDataTree >> collectDataTreeItemsFrom: anArrayOfAssociationsAndComments level: level in: aCollection [

	anArrayOfAssociationsAndComments do: [ :each |
		each isHeraDataComment
			ifTrue: [ aCollection add: each ]
			ifFalse: [
				aCollection add: (HeraDataTreeItem new level: level; text: each key).
				self collectDataTreeItemsFrom: each value level: level + 1 in: aCollection ] ]
]

{ #category : 'accessing' }
HeraDataTree >> data [

	^ data
]

{ #category : 'initialization' }
HeraDataTree >> data: anArrayOfDataTreeItemsAndComments [

	elements := anArrayOfDataTreeItemsAndComments.
	data := self withoutComments: anArrayOfDataTreeItemsAndComments
]

{ #category : 'private' }
HeraDataTree >> dataTreeNodesFrom: anArrayOfAssociations level: level [

	^ anArrayOfAssociations collect: [ :each |
		HeraDataTreeNode new
			level: level;
			text: each key;
			children: (self dataTreeNodesFrom: each value level: level + 1) ]
]

{ #category : 'private' }
HeraDataTree >> deepestLevel [

	^ data inject: 0 into: [ :accu :each | accu max: each level ]
]

{ #category : 'private' }
HeraDataTree >> deepestLevelIn: arrayOfDataTreeNodes [

	^ arrayOfDataTreeNodes inject: 0 into: [ :accu : each |
		(self deepestLevelIn: each children) max: (each level max: accu) ]
]

{ #category : 'comparing' }
HeraDataTree >> hash [

	^ self data hash
]

{ #category : 'initialization' }
HeraDataTree >> initializeDataFrom: anArrayOfAssociations [

	self data: (self collectDataTreeItemsFrom: anArrayOfAssociations)
]

{ #category : 'accessing' }
HeraDataTree >> parameters [

	self data ifNil: [ ^ Set new ].
	^ self data inject: Set new into: [ :accu :dataTreeItem |
		accu addAll: (HeraParameterizedString new string: dataTreeItem text) parameters; yourself ]
]

{ #category : 'printing' }
HeraDataTree >> printDataTreeNodes: arrayOfDataTreeItems formattedOn: aStream indentation: aNumberOfTabs deepestLevel: deepestLevel [

	| arrows |
	arrows := String new: 4 withAll: $>.
	arrayOfDataTreeItems withIndexDo: [ :each :index |
		(each level = 1 and: [ index = 1]) ifFalse: [ aStream cr ].
		aStream
			tab: aNumberOfTabs;
			nextPutAll: ((String new: each level withAll: $>) padRightTo: deepestLevel with: Character space);
			space;
			nextPutAll: (String new: (each level - 1) * 2 withAll: Character space);
			nextPutAll: each text.
		self printDataTreeNodes: each children formattedOn: aStream indentation: aNumberOfTabs deepestLevel: deepestLevel ]
]

{ #category : 'printing' }
HeraDataTree >> printFormattedOn: aStream indentation: aNumberOfTabs [

	HeraScriptGenerator new
		stream: aStream;
		indentation: aNumberOfTabs;
		nextPutDataTree: self
]

{ #category : 'printing' }
HeraDataTree >> printOn: aStream [

	self printFormattedOn: aStream indentation: 0
]
