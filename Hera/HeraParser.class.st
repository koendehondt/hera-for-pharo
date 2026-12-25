Class {
	#name : 'HeraParser',
	#superclass : 'Object',
	#instVars : [
		'scanner',
		'currentToken',
		'previousToken',
		'parseError',
		'parsedTags',
		'parsedComments'
	],
	#category : 'Hera-Parser',
	#package : 'Hera',
	#tag : 'Parser'
}

{ #category : 'parsing - comments' }
HeraParser >> addPreParsedCommentsTo: anExamplesDataTableAstNode [
	"No step can follow the examples, so the comments after the last row are part of the examples."

	| dataTable |
	parsedComments ifEmpty: [ ^ self ].
	dataTable := anExamplesDataTableAstNode dataTable.
	anExamplesDataTableAstNode end: parsedComments last end.
	dataTable data: dataTable elements , self consumePreParsedDataComments
]

{ #category : 'parsing' }
HeraParser >> commentNodeFrom: aCommentToken [

	^ HeraCommentAstNode new
		text: aCommentToken text allButFirst trimBoth;
		start: aCommentToken start;
		end: aCommentToken end
]

{ #category : 'parsing - comments' }
HeraParser >> consumePreParsedComments [

	| commentNodes |
	commentNodes := parsedComments.
	parsedComments := #().
	^ commentNodes
]

{ #category : 'parsing - comments' }
HeraParser >> consumePreParsedDataComments [

	^ self consumePreParsedComments collect: [ :each | HeraDataComment new text: each text ]
]

{ #category : 'parsing - tags' }
HeraParser >> consumePreParsedTags [

	| tags |
	tags := parsedTags.
	parsedTags := #().
	^ tags
]

{ #category : 'parsing' }
HeraParser >> convertTreeItems: dataTreeItems [

	| roots currentLevel stack parentNode currentNode node |
	roots := HeraDataTreeNode new level: 0.
	stack := Stack with: roots.
	dataTreeItems do: [ :each |
		node := HeraDataTreeNode new level: each level; text: each text.
		currentLevel := stack top level.
		[ each level < currentLevel ] whileTrue: [
			stack pop.
			currentLevel := currentLevel - 1 ].
		each level = currentLevel ifTrue: [
			stack pop.
			parentNode := stack top.
			parentNode addChild: node.
			stack push: node ].
		each level = (currentLevel + 1) ifTrue: [
			currentNode := stack top.
			currentNode addChild: node.
			stack push: node ].
		each level > (currentLevel + 1) ifTrue: [
			self error: 'This indicates an error in the given data tree items.' ] ].
	^ roots children
]

{ #category : 'parsing' }
HeraParser >> dataTreeItemFrom: aDataTreeToken [

	| matcher level text |
	"The first > character is already read."
	matcher := '(>*)(.*)' asRegex.
	matcher matches: aDataTreeToken text.
	level := (matcher subexpression: 2) size + 1.
	text := (matcher subexpression: 3) trimBoth.
	^ HeraDataTreeItem new
		level: level;
		text: text
]

{ #category : 'parsing' }
HeraParser >> dataValuesFrom: aDataTableToken [

	| concatenatedValues |
	concatenatedValues := aDataTableToken text.
	(concatenatedValues notEmpty and: [concatenatedValues last = $|]) ifTrue: [
		^ ($| split: concatenatedValues allButLast) collect: [ :each | each trimBoth ] as: Array ].
	self parseError: 'Data table row not closed with |' from: aDataTableToken end to: aDataTableToken end
]

{ #category : 'parsing' }
HeraParser >> descriptionNodeFrom: tokens [

	| lastTextualToken |
	(tokens isNotEmpty and: [ tokens last isEndOfLineToken ]) ifTrue: [ tokens removeLast ].
	tokens ifEmpty: [ ^ nil ].
	lastTextualToken := tokens reversed detect: [ :each | each isEndOfLineToken not ] ifNone: [ tokens last ].
	^ HeraDescriptionAstNode new
		lines: (tokens collect: [ :each | each isEndOfLineToken ifTrue: [ '' ] ifFalse: [ each text ] ]);
		start: tokens first start;
		end: lastTextualToken end
]

{ #category : 'initialization' }
HeraParser >> initializeParserWith: aTextOrString [

	scanner := HeraScanner on: (ReadStream on: aTextOrString asString).
	parsedTags := #().
	parsedComments := #().
	currentToken := HeraEndOfLineToken new start: 1
]

{ #category : 'parsing' }
HeraParser >> nextToken [

	previousToken := currentToken.
	currentToken := scanner scanToken.
	^ currentToken
]

{ #category : 'parsing' }
HeraParser >> parseBackground [

	| start end steps description descriptionTokens |
	currentToken isBackgroundToken ifFalse: [ ^ nil ].
	start := currentToken start.
	end := currentToken end.
	self nextToken.
	(currentToken isEndOfFileToken or: [ currentToken isEndOfLineToken ]) ifFalse: [
		self parseError: 'Text after background keyword is not allowed' from: start to: end ].
	description := nil.
	steps := OrderedCollection new.
	currentToken isEndOfFileToken ifFalse: [
		descriptionTokens := self parseDescriptionTokens.
		steps addAll: ((self removeTrailingCommentTokensFrom: descriptionTokens) collect: [ :each | self commentNodeFrom: each ]).
		description := self descriptionNodeFrom: descriptionTokens ].
	steps addAll: (self parseStepsRestricted: [ :stepToken |
		stepToken isAllowedInBackground ifFalse: [
			self parseError: 'This step is not allowed in a background' from: stepToken start to: stepToken end ] ]).
	^ HeraBackgroundAstNode new
		description: description;
		steps: steps;
		start: start;
		end: end
]

{ #category : 'parsing' }
HeraParser >> parseComment [
	"The comment token has already been read."

	| commentNode |
	commentNode := self commentNodeFrom: currentToken.
	self skipEndOfLineToken.
	self skipEmptyLines.
	^ commentNode
]

{ #category : 'parsing' }
HeraParser >> parseDataTableAs: dataTableAstNodeClass [
	"The first token has already been read, and so have the comments before it. Answer nil when it is not a DataTableToken.
	The comments after the last row are not part of the data table."

	| elements rowSizes end start |
	currentToken isDataTableToken ifFalse: [ ^ nil ].
	start := self startOfData.
	rowSizes := Set new.
	elements := OrderedCollection new.
	[ currentToken isDataTableToken ] whileTrue: [ | cellValues |
		cellValues := self dataValuesFrom: currentToken.
		rowSizes add: cellValues size.
		elements
			addAll: self consumePreParsedDataComments;
			add: cellValues.
		end := currentToken end.
		self skipEndOfLineToken.
		self skipEmptyLines.
		self preParseComments ].
	rowSizes size > 1 ifTrue: [
		self parseError: 'Data table has missing cells' from: start to: end ].
	^ dataTableAstNodeClass new
		dataTable: (HeraDataTable new data: elements asArray);
		start: start;
		end: end
]

{ #category : 'parsing' }
HeraParser >> parseDataTableStepArgument [

	^ self parseDataTableAs: HeraDataTableStepArgumentAstNode
]

{ #category : 'parsing' }
HeraParser >> parseDataTreeStepArgument [
	"DataTreeToken has already been read, and so have the comments before it.
	The comments after the last item are not part of the data tree."

	| elements dataTreeItems end start firstToken lastToken |
	firstToken := currentToken.
	start := self startOfData.
	elements := OrderedCollection new.
	dataTreeItems := OrderedCollection new.
	[ currentToken isDataTreeToken ] whileTrue: [ | dataTreeItem |
		dataTreeItem := self dataTreeItemFrom: currentToken.
		dataTreeItems add: dataTreeItem.
		elements
			addAll: self consumePreParsedDataComments;
			add: dataTreeItem.
		end := currentToken end.
		lastToken := currentToken.
		self skipEndOfLineToken.
		self skipEmptyLines.
		self preParseComments ].
	self validateDataTreeItems: dataTreeItems onErrorDo: [ :message |
		self parseError: message from: firstToken start to: lastToken end ].
	^ HeraDataTreeStepArgumentAstNode new
		dataTree: (HeraDataTree new data: elements asArray);
		start: start;
		end: end
]

{ #category : 'parsing' }
HeraParser >> parseDescription [

	^ self descriptionNodeFrom: self parseDescriptionTokens
]

{ #category : 'parsing' }
HeraParser >> parseDescriptionTokens [
	"Answer the text tokens and comment tokens of a description, with an end of line token for each empty line."

	| tokens |
	tokens := OrderedCollection new.
	self skipEmptyLines.
	[ currentToken isTextToken or: [ currentToken isCommentToken or: [ currentToken isEndOfLineToken ] ] ] whileTrue: [
		currentToken isEndOfLineToken
			ifTrue: [ previousToken isEndOfLineToken ifTrue: [ tokens add: currentToken ] ]
			ifFalse: [
				tokens add: currentToken.
				self skipEndOfLineToken ].
		self nextToken ].
	^ tokens
]

{ #category : 'parsing' }
HeraParser >> parseDocStringStepArgument [
	"DocStringToken has already been read, and so have the comments before it."

	| unindentedLines docStringToken start comments |
	docStringToken := currentToken.
	start := self startOfData.
	comments := self consumePreParsedDataComments.
	unindentedLines := self removeIndentation: docStringToken.
	self skipEmptyLines.
	^ HeraDocStringStepArgumentAstNode new
		docString: (HeraDocString new lines: comments asArray , unindentedLines asArray);
		start: start;
		end: docStringToken end
]

{ #category : 'accessing' }
HeraParser >> parseError [

	^ parseError
]

{ #category : 'parsing' }
HeraParser >> parseError: aString from: sourceStartIndex to: sourceEndIndex [

	parseError := HeraParsingError new
		start: sourceStartIndex;
		end: sourceEndIndex.
	parseError signal: aString
]

{ #category : 'parsing' }
HeraParser >> parseExamples [

	| start end examplesDataTable |
	currentToken isExamplesToken ifFalse: [ ^ nil ].
	start := currentToken start.
	end := currentToken end.
	self skipEndOfLineToken.
	scanner skipWhiteSpace.
	self skipEmptyLines.
	self preParseComments.
	examplesDataTable := (self parseDataTableAs: HeraExamplesDataTableAstNode)
		ifNil: [ HeraExamplesDataTableAstNode new dataTable: HeraDataTable new; start: end; end: end ].
	self addPreParsedCommentsTo: examplesDataTable.
	^ HeraExamplesAstNode new
		examplesDataTable: examplesDataTable;
		start: start;
		end: examplesDataTable end
]

{ #category : 'parsing' }
HeraParser >> parseFeature [

	| title featureNode description scenarios titleToken background featureToken rules featureTags |
	[
		self skipEmptyLines.
		featureTags := self parseTags.
		currentToken isFeatureToken ifFalse: [
			self parseError: 'Feature keyword expected' from: currentToken start to: currentToken end ].
		featureToken := currentToken.
		titleToken := self tryScanTextToken.
		titleToken isTextToken ifFalse: [
			self parseError: 'Feature name expected after feature keyword' from: featureToken start to: featureToken end ].
		title := HeraTitleAstNode new
			text: titleToken text;
			start: titleToken start;
			end: titleToken end.
		self nextToken.
		description := nil.
		rules := OrderedCollection new.
		scenarios := OrderedCollection new.
		currentToken isEndOfFileToken ifFalse: [ description := self parseDescription ].
		currentToken isEndOfFileToken ifFalse: [ background := self parseBackground ].
		currentToken isEndOfFileToken ifFalse: [
			self preParseTags.
			scenarios := self parseScenarios.
			rules := self parseRules ].
		currentToken isEndOfFileToken ifFalse: [
			self parseError: 'Scenario keyword, Scenario Outline keyword, or Rule keyword expected' from: currentToken start to: currentToken end ].
		featureNode := HeraFeatureAstNode new.
		featureNode
			title: title;
			tags: featureTags;
			description: description;
			background: background;
			scenarios: scenarios;
			rules: rules;
			start: featureToken start;
			end: scanner position.
	] on: HeraParsingError do: [ ^ nil ].
	^ featureNode
]

{ #category : 'parsing' }
HeraParser >> parseRule [

	| ruleNode description scenarios titleToken ruleToken title background tags |
	"ruleToken has already been read."
	tags := self consumePreParsedTags.
	ruleToken := currentToken.
	titleToken := self tryScanTextToken.
	titleToken isTextToken ifFalse: [
		self parseError: 'Rule title expected after rule keyword' from: ruleToken start to: ruleToken end ].
	title := HeraTitleAstNode new
		text: titleToken text;
		start: titleToken start;
		end: titleToken end.
	self skipEndOfLineToken.
	description := nil.
	scenarios := OrderedCollection new.
	currentToken isEndOfFileToken ifFalse: [ description := self parseDescription ].
	currentToken isEndOfFileToken ifFalse: [ background := self parseBackground ].
	currentToken isEndOfFileToken ifFalse: [
		self preParseTags.
		scenarios := self parseScenarios ].
	ruleNode := HeraRuleAstNode new.
	ruleNode
		tags: tags;
		title: title;
		description: description;
		background: background;
		scenarios: scenarios;
		start: ruleToken start;
		end: scanner position.
	^ ruleNode
]

{ #category : 'parsing' }
HeraParser >> parseRules [

	| ruleNodes |
	ruleNodes := OrderedCollection new.
	[ currentToken isRuleToken ] whileTrue: [
		ruleNodes add: self parseRule.
		self preParseTagsIfConsumed ].
	^ ruleNodes
]

{ #category : 'parsing' }
HeraParser >> parseScenario [

	| scenarioNode tags description descriptionTokens steps titleToken scenarioToken title start end isParsingScenarioOutline |
	"scenarioToken or scenarioOutlineToken has already been read."
	tags := self consumePreParsedTags.
	isParsingScenarioOutline := currentToken isScenarioOutlineToken.
	scenarioNode := currentToken isScenarioToken
		ifTrue: [ HeraScenarioAstNode new ]
		ifFalse: [ isParsingScenarioOutline
			ifTrue: [ HeraScenarioOutlineAstNode new ]
			ifFalse: [ self parseError: 'Scenario or Scenario Outline keyword expected' from: currentToken start to: currentToken end ] ].
	scenarioToken := currentToken.
	titleToken := self tryScanTextToken.
	titleToken isTextToken ifFalse: [
		self parseError: 'Scenario title expected after scenario keyword' from: scenarioToken start to: scenarioToken end ].
	title := HeraTitleAstNode new
		text: titleToken text;
		start: titleToken start;
		end: titleToken end.
	self skipEndOfLineToken.
	description := nil.
	steps := OrderedCollection new.
	currentToken isEndOfFileToken ifFalse: [
		descriptionTokens := self parseDescriptionTokens.
		steps addAll: ((self removeTrailingCommentTokensFrom: descriptionTokens) collect: [ :each | self commentNodeFrom: each ]).
		description := self descriptionNodeFrom: descriptionTokens ].
	currentToken isEndOfFileToken ifFalse: [ steps addAll: (self parseStepsRestricted: [ :ignore | ]) ].
	start := tags ifEmpty: [ scenarioToken start ] ifNotEmpty: [ tags first start ].
	end := steps ifEmpty: [ title end ] ifNotEmpty: [ steps last end ].
	scenarioNode
		tags: tags;
		title: title;
		description: description;
		steps: steps;
		start: start;
		end: end.
	isParsingScenarioOutline ifFalse: [ ^ scenarioNode ].
	self parseExamples ifNotNil: [ :examples |
		scenarioNode
			examples: examples;
			end: examples end ].
	^ scenarioNode
]

{ #category : 'parsing' }
HeraParser >> parseScenarios [

	| scenarioNodes |
	scenarioNodes := OrderedCollection new.
	[ currentToken isScenarioToken or: [ currentToken isScenarioOutlineToken or: [ currentToken isTagToken ] ] ] whileTrue: [
		scenarioNodes add: self parseScenario.
		self preParseTagsIfConsumed ].
	^ scenarioNodes
]

{ #category : 'parsing' }
HeraParser >> parseStep [
	"The step token has already been read."

	| stepNode description stepToken |
	stepNode := currentToken stepAstNodeClass new.
	stepToken := currentToken.
	self nextToken.
	currentToken isTextToken ifFalse: [
		self parseError: 'Step description expected after step keyword' from: stepToken start to: stepToken end ].
	description := currentToken text.
	stepNode
		description: description;
		start: stepToken start;
		end: currentToken end.
	self skipEndOfLineToken.
	scanner skipWhiteSpace.
	self skipEmptyLines.
	self preParseComments.
	self parseStepArgument ifNotNil: [ :argumentAstNode |
		stepNode
			argument: argumentAstNode;
			end: argumentAstNode end ].
	^ stepNode
]

{ #category : 'parsing' }
HeraParser >> parseStepArgument [
	"The first token has already been read, and so have the comments before it."

	currentToken isDataTableToken ifTrue: [ ^ self parseDataTableStepArgument ].
	currentToken isDocStringToken ifTrue: [ ^ self parseDocStringStepArgument ].
	currentToken isDataTreeToken ifTrue: [ ^ self parseDataTreeStepArgument ].
	^ nil
]

{ #category : 'parsing' }
HeraParser >> parseStepsRestricted: aBlock [

	| stepNodes |
	currentToken isEndOfLineToken ifTrue: [ self skipEmptyLines ].
	stepNodes := OrderedCollection new.
	[ currentToken isStepToken or: [ currentToken isCommentToken ] ] whileTrue: [
		aBlock value: currentToken.
		currentToken isCommentToken
			ifTrue: [ stepNodes add: self parseComment ]
			ifFalse: [
				stepNodes
					add: self parseStep;
					addAll: self consumePreParsedComments ].
		currentToken isEndOfLineToken ifTrue: [ self skipEmptyLines ] ].
	(currentToken isEndOfFileToken or: [ currentToken isRuleToken or: [ currentToken isTagToken or: [ currentToken isScenarioToken or: [ currentToken isScenarioOutlineToken or: [ currentToken isExamplesToken ] ] ] ] ])
		ifFalse: [ self parseError: 'Step, step argument, or scenario expected' from: currentToken start to: currentToken end ].
	^ stepNodes
]

{ #category : 'parsing - tags' }
HeraParser >> parseTags [

	| tags start |
	tags := OrderedCollection new.
	[ currentToken isTagToken ] whileTrue: [ | tagNode |
		tagNode := HeraTagAstNode named: currentToken text.
		tagNode start: currentToken start; end: currentToken end.
		tags add: tagNode.
		self skipEndOfLineToken.
		self nextToken.
		start := scanner position ].
	^ tags asArray
]

{ #category : 'parsing - comments' }
HeraParser >> preParseComments [
	"Parse the comments at the current position. The next token decides whether they belong to a data table, a data tree, a doc string, or the steps."

	| commentNodes |
	commentNodes := OrderedCollection new.
	[ currentToken isCommentToken ] whileTrue: [ commentNodes add: self parseComment ].
	parsedComments := commentNodes
]

{ #category : 'parsing - tags' }
HeraParser >> preParseTags [

	parsedTags := self parseTags
]

{ #category : 'parsing - tags' }
HeraParser >> preParseTagsIfConsumed [

	^ parsedTags ifEmpty: [ self preParseTags ]
]

{ #category : 'parsing' }
HeraParser >> removeIndentation: docStringToken [

	| tabs unindentedLines indentation lines |
	indentation := docStringToken indentation.
	lines := docStringToken lines.
	tabs := String new: indentation withAll: Character tab.
	unindentedLines := OrderedCollection new.
	lines first ifNotEmpty: [
		self parseError: 'Text after """ is not allowed' from: docStringToken start + 3 to: docStringToken start + 2 + lines first size ].
	(scanner lineDoesNotStartWithThreeDoubleQuotes: lines last) ifTrue: [
		self parseError: 'Doc string is not closed with """' from: docStringToken start to: docStringToken end ].
	lines allButFirstDo: [ :eachLine | | indentationPrefix |
		indentationPrefix := eachLine ifEmpty: [ '' ] ifNotEmpty: [ eachLine copyFrom: 1 to: indentation ].
		indentationPrefix = tabs ifFalse: [
			self parseError: 'Inconsistent indentation of doc string' from: docStringToken start to: docStringToken end ].
		unindentedLines add: (eachLine copyFrom: indentation + 1 to: eachLine size) ].
	unindentedLines last size > 3 ifTrue: [
			self parseError: 'Text after """ is not allowed' from: docStringToken end - unindentedLines last size + 4 to: docStringToken end ].
	unindentedLines removeLast.
	^ unindentedLines
]

{ #category : 'parsing' }
HeraParser >> removeTrailingCommentTokensFrom: descriptionTokens [
	"Remove the comments after the last line of text in the description, and answer them. They are not part of the description."

	| lastTextIndex commentTokens |
	lastTextIndex := descriptionTokens findLast: [ :each | each isTextToken ].
	commentTokens := (descriptionTokens allButFirst: lastTextIndex) select: [ :each | each isCommentToken ].
	commentTokens ifNotEmpty: [ descriptionTokens removeLast: descriptionTokens size - lastTextIndex ].
	^ commentTokens
]

{ #category : 'parsing' }
HeraParser >> skipEmptyLines [

	| skippedEmptyLines |
	skippedEmptyLines := false.
	[
		| foundEmptyLine |
		foundEmptyLine := self nextToken isEndOfLineToken and: [ previousToken isEndOfLineToken ].
		skippedEmptyLines := skippedEmptyLines or: [ foundEmptyLine ].
		foundEmptyLine ] whileTrue.
	^ skippedEmptyLines
]

{ #category : 'parsing' }
HeraParser >> skipEndOfLineToken [

	self nextToken.
	currentToken isEndOfFileToken ifTrue: [ ^ self ].
	currentToken isEndOfLineToken ifTrue: [ ^ self ].
	self flag: 'This is an internal errror. It should not bubble up to the user of the receiver.'.
	self parseError: 'End of line expected' from: currentToken start to: currentToken end
]

{ #category : 'parsing' }
HeraParser >> startOfData [
	"Answer the start of a data table, a data tree, or a doc string, including the comments before it."

	^ (parsedComments ifEmpty: [ currentToken ] ifNotEmpty: [ parsedComments first ]) start
]

{ #category : 'parsing' }
HeraParser >> tryScanTextToken [

	previousToken := currentToken.
	currentToken := scanner tryScanTextToken.
	^ currentToken
]

{ #category : 'parsing' }
HeraParser >> validateDataTreeItems: dataTreeItems onErrorDo: aBlock [

	| currentLevel message root |
	root := dataTreeItems first.
	root level = 1 ifFalse: [ 
		message := 'Item 1 in the data tree has level {1} while level 1 is expected.' format: { root level }.
		aBlock value: message.
		^ self ].
	currentLevel := 1.
	dataTreeItems withIndexDo: [ :each :index |
		each level <= (currentLevel + 1) ifFalse: [
			message := 'Item {1} in the data tree has level {2} while maximum level {3} is expected.' format: { index . each level . currentLevel + 1 }.
			aBlock value: message.
			^ self ].
		currentLevel := each level ]
]
