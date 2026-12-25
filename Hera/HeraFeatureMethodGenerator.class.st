Class {
	#name : 'HeraFeatureMethodGenerator',
	#superclass : 'HeraAstVisitor',
	#instVars : [
		'stream',
		'generatedSelector',
		'indentation'
	],
	#category : 'Hera-Generation',
	#package : 'Hera',
	#tag : 'Generation'
}

{ #category : 'private' }
HeraFeatureMethodGenerator >> allowedMethodSelectorCharacter: aCharacter [

	^ aCharacter isLetter or: [ aCharacter isDigit or: [ aCharacter = $_ ] ]
]

{ #category : 'private' }
HeraFeatureMethodGenerator >> convertTreeItemsToTreeNodes: dataTreeItemsAndComments [
	"A comment has no level. Add it before the item that follows it."

	| roots currentLevel stack parentNode node comments |
	roots := HeraDataTreeNode new level: 0.
	stack := Stack with: roots.
	comments := OrderedCollection new.
	dataTreeItemsAndComments do: [ :each |
		each isHeraDataComment
			ifTrue: [ comments add: each ]
			ifFalse: [
				currentLevel := stack top level.
				each level > (currentLevel + 1) ifTrue: [
					self error: 'This indicates an error in the given data tree items.' ].
				[ each level <= stack top level ] whileTrue: [ stack pop ].
				parentNode := stack top.
				comments do: [ :comment | parentNode addChild: comment ].
				comments removeAll.
				node := HeraDataTreeNode new level: each level; text: each text.
				parentNode addChild: node.
				stack push: node ] ].
	comments do: [ :comment | roots addChild: comment ].
	^ roots children
]

{ #category : 'private' }
HeraFeatureMethodGenerator >> decreaseIndentation [

	indentation := indentation - 1
]

{ #category : 'private' }
HeraFeatureMethodGenerator >> generate: aSelector forAstNode: aScenarioAstNode [

	stream crtab: indentation.
	aScenarioAstNode isEmpty ifFalse: [ stream nextPut: $( ].
	stream
		nextPutAll: 'self ';
		nextPutAll: aSelector;
		nextPutAll: ': ';
		print: aScenarioAstNode title text.
	aScenarioAstNode isEmpty ifFalse: [ stream nextPut: $) ].
	aScenarioAstNode tags ifNotEmpty: [
		self increaseIndentation.
		stream
			crtab: indentation;
			nextPutAll: 'tags: {'.
		self increaseIndentation.
		stream crtab: indentation.
		aScenarioAstNode tags
			do: [ :each | each accept: self ]
			separatedBy: [ stream space; nextPut: $.; crtab: indentation ].
		stream
			space;
			nextPut: $}.
		self decreaseIndentation.
		(aScenarioAstNode description isNotNil or: [ aScenarioAstNode steps isNotEmpty]) ifTrue: [ stream nextPut: $; ].
		self decreaseIndentation ].
	aScenarioAstNode description ifNotNil: [ :description |
		self increaseIndentation.
		self visit: description .
		aScenarioAstNode steps ifNotEmpty: [ stream nextPut: $; ].
		self decreaseIndentation ].
	aScenarioAstNode steps
		do: [ :each |
			self increaseIndentation.
			self visit: each.
			self decreaseIndentation ]
		separatedBy: [ stream nextPut: $; ]
]

{ #category : 'accessing' }
HeraFeatureMethodGenerator >> generatedCode [

	^ stream contents
]

{ #category : 'accessing' }
HeraFeatureMethodGenerator >> generatedSelector [

	^ generatedSelector
]

{ #category : 'accessing' }
HeraFeatureMethodGenerator >> generatedSelector: aSymbol [

	generatedSelector := aSymbol
]

{ #category : 'private' }
HeraFeatureMethodGenerator >> increaseIndentation [

	indentation := indentation + 1
]

{ #category : 'initialization' }
HeraFeatureMethodGenerator >> initialize [

	super initialize.
	stream := (String new: 1000) writeStream.
	indentation := 0
]

{ #category : 'private' }
HeraFeatureMethodGenerator >> nextPutDataComment: aDataComment [

	stream
		nextPutAll: '(self dataComment: ';
		print: aDataComment text;
		nextPut: $)
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> nextPutDataTable: dataTable [

	stream nextPutAll: '(self dataTable: {'.
	self increaseIndentation.
	dataTable elements
		do: [ :each |
			stream crtab: indentation.
			each isHeraDataComment
				ifTrue: [ self nextPutDataComment: each ]
				ifFalse: [ self nextPutDataTableRow: each ] ]
		separatedBy: [
			stream
				space;
				nextPut: $. ].
	stream nextPutAll: ' })'.
	self decreaseIndentation
]

{ #category : 'private' }
HeraFeatureMethodGenerator >> nextPutDataTableRow: anArrayOfStrings [

	stream nextPut: ${.
	anArrayOfStrings
		do: [ :eachValue |
			stream
				space;
				print: eachValue;
				space ]
		separatedBy: [ stream nextPut: $. ].
	stream nextPut: $}
]

{ #category : 'accessing' }
HeraFeatureMethodGenerator >> suggestedFeatureMethodSelectorFor: featureTitleString [

	| camelCaseTitle |
	camelCaseTitle := featureTitleString asCamelCase select: [ :char | self allowedMethodSelectorCharacter: char ].
	^ ('feature{1}' format: { camelCaseTitle }) asSymbol
]

{ #category : 'initialization' }
HeraFeatureMethodGenerator >> useSuggestedFeatureMethodSelectorFor: featureTitleString [

	self generatedSelector: (self suggestedFeatureMethodSelectorFor: featureTitleString)
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitAndAstNode: aGivenAstNode [

	self visitStepAstNode: aGivenAstNode named: 'and'
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitAstNodeWithDataTable: aDataTableStepArgumentAstNode [

	stream nextPutAll: ' with: '.
	self nextPutDataTable: aDataTableStepArgumentAstNode dataTable
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitBackgroundAstNode: aBackgroundAstNode [

	| parenthesesNeeded |
	stream crtab: indentation.
	stream nextPutAll: 'background: '.
	parenthesesNeeded := aBackgroundAstNode description isNotNil or: [ aBackgroundAstNode steps isNotEmpty ].
	parenthesesNeeded ifTrue: [stream nextPut: $( ].
	stream nextPutAll: 'self background'.
	aBackgroundAstNode description ifNotNil: [ :description |
		self increaseIndentation.
		self visit: description.
		aBackgroundAstNode steps ifNotEmpty: [ stream nextPut: $; ].
		self decreaseIndentation ].
	aBackgroundAstNode steps
		do: [ :each |
			self increaseIndentation.
			self visit: each.
			self decreaseIndentation ]
		separatedBy: [ stream nextPut: $; ].
	parenthesesNeeded ifTrue: [stream nextPut: $) ]
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitButAstNode: aGivenAstNode [

	self visitStepAstNode: aGivenAstNode named: 'but'
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitCommentAstNode: aCommentAstNode [

	stream
		crtab: indentation;
		nextPutAll: 'comment: ';
		print: aCommentAstNode text
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitDataTableStepArgumentAstNode: aDataTableStepArgumentAstNode [

	stream nextPutAll: ' with: '.
	self nextPutDataTable: aDataTableStepArgumentAstNode dataTable
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitDataTreeStepArgumentAstNode: aDataTreeStepArgumentAstNode [

	stream nextPutAll: ' with: (self dataTree: {'.
	self writeDataTree: (self convertTreeItemsToTreeNodes: aDataTreeStepArgumentAstNode dataTree elements).
	stream nextPutAll: ' })'
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitDescriptionAstNode: aDescriptionAstNode [

	stream
		crtab: indentation;
		nextPutAll: 'description: {'.
	self increaseIndentation.
	stream
		crtab: indentation.
	aDescriptionAstNode lines
		do: [ :each | stream print: each ]
		separatedBy: [ stream space; nextPut: $.; crtab: indentation ].
	stream
		space;
		nextPut: $}.
	self decreaseIndentation
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitDocStringStepArgumentAstNode: aDocStringStepArgumentAstNode [

	stream nextPutAll: ' with: (self docString: {'.
	self increaseIndentation.
	aDocStringStepArgumentAstNode docString elements
		do: [ :each |
			stream crtab: indentation.
			each isHeraDataComment
				ifTrue: [ self nextPutDataComment: each ]
				ifFalse: [ stream print: each ] ]
		separatedBy: [ stream nextPutAll: ' .' ].
	stream nextPutAll: ' })'.
	self decreaseIndentation
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitExamplesAstNode: anExamplesAstNode [

	stream nextPutAll: 'examples: '.
	self visit: anExamplesAstNode examplesDataTable
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitExamplesDataTableAstNode: anExamplesDataTableAstNode [

	self nextPutDataTable: anExamplesDataTableAstNode dataTable
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitFeatureAstNode: aFeatureAstNode [

	stream
		nextPutAll: self generatedSelector;
		cr.
	self increaseIndentation.
	stream
		crtab: indentation;
		nextPutAll: '<heraFeature: ';
		print: aFeatureAstNode title text;
		nextPut: $>;
		cr.
	stream
		crtab: indentation;
		nextPutAll: '^ '.
	aFeatureAstNode isEmpty ifFalse: [ stream nextPut: $( ].
	stream
		nextPutAll: 'self feature: ';
		print: aFeatureAstNode title text.
	aFeatureAstNode isEmpty ifFalse: [ stream nextPut: $) ].
	aFeatureAstNode tags ifNotEmpty: [
		self increaseIndentation.
		stream
			crtab: indentation;
			nextPutAll: 'tags: {'.
		self increaseIndentation.
		stream
			crtab: indentation.
		aFeatureAstNode tags
			do: [ :each | each accept: self ]
			separatedBy: [ stream space; nextPut: $.; crtab: indentation ].
		stream
			space;
			nextPut: $}.
		self decreaseIndentation.
		(aFeatureAstNode description isNotNil or: [ aFeatureAstNode background isNotNil or: [ aFeatureAstNode scenarios isNotEmpty or: [ aFeatureAstNode rules isNotEmpty ] ] ]) ifTrue: [ stream nextPut: $; ].
		self decreaseIndentation ].
	aFeatureAstNode description ifNotNil: [ :description |
		self increaseIndentation.
		self visit: description.
		(aFeatureAstNode background isNotNil or: [ aFeatureAstNode scenarios isNotEmpty or: [ aFeatureAstNode rules isNotEmpty ]]) ifTrue: [ stream nextPut: $; ].
		self decreaseIndentation ].
	aFeatureAstNode background ifNotNil: [ :background |
		self increaseIndentation.
		self visit: background.
		(aFeatureAstNode scenarios isNotEmpty or: [ aFeatureAstNode rules isNotEmpty ]) ifTrue: [ stream nextPut: $; ].
		self decreaseIndentation ].
	aFeatureAstNode scenarios ifNotEmpty: [
		self increaseIndentation.
		stream
			crtab: indentation;
			nextPutAll: 'scenarios: ';
			nextPut: ${.
		aFeatureAstNode scenarios
			do: [ :each |
				self increaseIndentation.
				self visit: each.
				self decreaseIndentation. ]
			separatedBy: [ stream space; nextPut: $. ].
		stream
			space;
			nextPut: $}.
			aFeatureAstNode rules ifNotEmpty: [ stream nextPut: $; ].
		self decreaseIndentation ].
	aFeatureAstNode rules ifNotEmpty: [
		self increaseIndentation.
		stream
			crtab: indentation;
			nextPutAll: 'rules: ';
			nextPut: ${.
		aFeatureAstNode rules
			do: [ :each |
				self increaseIndentation.
				self visit: each.
				self decreaseIndentation ]
			separatedBy: [ stream space; nextPut: $. ].
		stream
			space;
			nextPut: $}.
		self decreaseIndentation ].
	self decreaseIndentation
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitGivenAstNode: aGivenAstNode [

	self visitStepAstNode: aGivenAstNode named: 'given'
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitRuleAstNode: aRuleAstNode [

	stream crtab: indentation.
	aRuleAstNode isEmpty ifFalse: [ stream nextPut: $( ].
	stream
		nextPutAll: 'self rule: ';
		print: aRuleAstNode title text.
	aRuleAstNode isEmpty ifFalse: [ stream nextPut: $) ].
	aRuleAstNode tags ifNotEmpty: [
		self increaseIndentation.
		stream
			crtab: indentation;
			nextPutAll: 'tags: {'.
		self increaseIndentation.
		stream
			crtab: indentation.
		aRuleAstNode tags
			do: [ :each | each accept: self ]
			separatedBy: [ stream space; nextPut: $.; crtab: indentation ].
		stream
			space;
			nextPut: $}.
		self decreaseIndentation.
		(aRuleAstNode description isNotNil or: [ aRuleAstNode background isNotNil or: [ aRuleAstNode scenarios isNotEmpty ] ]) ifTrue: [ stream nextPut: $; ].
		self decreaseIndentation ].
	self increaseIndentation.
	aRuleAstNode description ifNotNil: [ :description |
		self visit: description .
		(aRuleAstNode background isNotNil or: [ aRuleAstNode scenarios isNotEmpty]) ifTrue: [ stream nextPut: $; ] ].
	aRuleAstNode background ifNotNil: [ :background |
		self visit: background.
		aRuleAstNode scenarios ifNotEmpty: [ stream nextPut: $; ] ].
	aRuleAstNode scenarios ifNotEmpty: [
		stream
			crtab: indentation;
			nextPutAll: 'scenarios: ';
			nextPut: ${.
		aRuleAstNode scenarios
			do: [ :each |
				self increaseIndentation.
				self visit: each.
				self decreaseIndentation ]
			separatedBy: [ stream space; nextPut: $. ].
		stream
			space;
			nextPut: $} ].
	self decreaseIndentation
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitScenarioAstNode: aScenarioAstNode [

	self generate: 'scenario' forAstNode: aScenarioAstNode
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitScenarioOutlineAstNode: aScenarioOutlineAstNode [


	self generate: 'scenarioOutline' forAstNode: aScenarioOutlineAstNode.
	aScenarioOutlineAstNode examples ifNotNil: [ :examplesAstNode |
		self increaseIndentation.
		stream nextPut: $;; crtab: indentation.
		self visit: examplesAstNode.
		self decreaseIndentation ]
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitStarAstNode: aStarAstNode [

	self visitStepAstNode: aStarAstNode named: 'star'
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitStepAstNode: aStepAstNode named: aString [

	stream
		crtab: indentation;
		nextPutAll: aString;
		nextPut: $:;
		space;
		print: aStepAstNode description.
	aStepAstNode argument ifNotNil: [ :argument | self visit: argument ]
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitTagAstNode: aTagAstNode [

	stream print: aTagAstNode name asSymbol
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitThenAstNode: aGivenAstNode [

	self visitStepAstNode: aGivenAstNode named: 'then'
]

{ #category : 'visiting' }
HeraFeatureMethodGenerator >> visitWhenAstNode: aGivenAstNode [

	self visitStepAstNode: aGivenAstNode named: 'when'
]

{ #category : 'private' }
HeraFeatureMethodGenerator >> writeDataTree: arrayOfDataTreeNodesAndComments [

	self increaseIndentation.
	arrayOfDataTreeNodesAndComments
		do: [ :each |
			stream crtab: indentation.
			each isHeraDataComment
				ifTrue: [ self nextPutDataComment: each ]
				ifFalse: [
					stream
						print: each text;
						nextPutAll: ' -> {'.
					self writeDataTree: each children.
					stream nextPutAll: ' }' ] ]
		separatedBy: [ stream nextPutAll: ' .' ].
	self decreaseIndentation
]
