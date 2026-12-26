Class {
	#name : 'HeraScriptEditor',
	#superclass : 'SpPresenterWithModel',
	#instVars : [
		'script',
		'submitBlock',
		'ast',
		'openStepBlock',
		'parser',
		'saveButton',
		'cancelButton',
		'modelChangedInProgress',
		'originalScript',
		'runScenarioBlock',
		'stepScenarioBlock',
		'debugScenarioBlock',
		'runButton',
		'stepByStepButton',
		'debugButton',
		'browseReferencesBlock',
		'toolbar'
	],
	#category : 'Hera-UI-Feature Browser',
	#package : 'Hera-UI',
	#tag : 'Feature Browser'
}

{ #category : 'accessing' }
HeraScriptEditor >> acceptanceTest [

	^ self model acceptanceTest
]

{ #category : 'private - menus' }
HeraScriptEditor >> addRunMenuGroupTo: parentGroup [

		parentGroup addGroupWith: [ :group |
			group
				beDisplayedAsGroup;
				addActionWith: [ :action |
					action		
						name: 'Run scenario';
						description: 'Run the selected feature';
						shortcutKey: $r meta;
						"actionEnabled: [ self hasSelectedFeature ];"
						action: [ self runScenario ] ];
				addActionWith: [ :action |
					action		
						name: 'Step scenario';
						description: 'Run the selected feature step by step';
						shortcutKey: $r meta shift;
						"actionEnabled: [ self hasSelectedFeature ];"
						action: [ self stepScenario ] ];
				addActionWith: [ :action |
					action		
						name: 'Debug scenario';
						description: 'Run the selected feature in debug mode';
						shortcutKey: $d meta;
						"actionEnabled: [ self hasSelectedFeature ];"
						action: [ self debugScenario ] ] ]
]

{ #category : 'private - menus' }
HeraScriptEditor >> addScriptMenuGroupTo: parentGroup [

		parentGroup addGroupWith: [ :group |
			group
				beDisplayedAsGroup;
				addActionWith: [ :action |
					action
						name: 'References';
						description: 'Browse references to this step';
						shortcutKey: $n meta;
						iconProvider: Hera settings;
						iconName: 'references';
						action: [ self browseReferences ] ];
				addActionWith: [ :action |
					action
						name: 'Toggle line comment';
						description: 'Comment or uncomment the selected lines';
						shortcutKey: $/ meta;
						action: [ self toggleLineComment ] ] ]
]

{ #category : 'private' }
HeraScriptEditor >> altKeyClick: event [

	| astNode searcher |
	ast ifNil: [ ^ self ].
	searcher := HeraTextBasedAstSearcher new.
	astNode := searcher
		textPosition: self caretPositionForAltClick;
		visit: ast.
	(astNode isNil or: [ astNode isStepNode not ]) ifTrue: [ ^ self ].
	openStepBlock value: astNode value: searcher lastScenarioOutlineAstNode
]

{ #category : 'private' }
HeraScriptEditor >> astForScript: aString [

	^ self parser
		initializeParserWith: aString;
		parseFeature
]

{ #category : 'actions' }
HeraScriptEditor >> browseFeatureMethod [

	self model featureMethod browse
]

{ #category : 'actions' }
HeraScriptEditor >> browseReferences [

	| caretPosition searcher astNode |
	self hasChanged ifTrue: [
		self inform: 'Please save the script first.'.
		^ self ].
	caretPosition := script selectionInterval first.
	searcher := HeraTextBasedAstSearcher new.
	astNode := searcher
		textPosition: caretPosition;
		beForSearchingStep;
		visit: ast.
	(astNode isNil or: [ astNode isStepNode not ]) ifTrue: [ ^ self ].
	browseReferencesBlock value: astNode value: searcher lastScenarioOutlineAstNode
]

{ #category : 'private' }
HeraScriptEditor >> buildAst: source [

	ast := self astForScript: source
]

{ #category : 'actions' }
HeraScriptEditor >> cancel [

	self modelChanged
]

{ #category : 'private' }
HeraScriptEditor >> caretPositionForAltClick [
	"Answer a position inside an AST node, even if the real caret position is located after the last character of the node.
	 This allows Alt-Clicking after a step to select it."

	| caretPosition |
	caretPosition := script selectionInterval first.
	caretPosition := caretPosition min: script text size.
	(script text at: caretPosition) = Character cr ifTrue: [ ^ caretPosition - 1 ].
	^ caretPosition
]

{ #category : 'initialization' }
HeraScriptEditor >> connectPresenters [

	script whenTextChangedDo: [ self updateAfterScriptChange ].
	script whenSubmitDo: [ :ignoredText | self save ].
	script eventHandler whenMouseUpDo: [ :event |
		event altKeyPressed ifTrue: [ self altKeyClick: event ] ].
	self installContextMenu
]

{ #category : 'actions' }
HeraScriptEditor >> debugScenario [

	| caretPosition astNode |
	self hasChanged ifTrue: [
		self inform: 'Please save the script first.'.
		^ self ].
	caretPosition := script selectionInterval first.
	astNode := HeraTextBasedAstSearcher new
		textPosition: caretPosition;
		beForSearchingScenario;
		visit: ast.
	(astNode isNil or: [ astNode isScenarioNode not ]) ifTrue: [ ^ self ].
	debugScenarioBlock value: astNode
]

{ #category : 'layout' }
HeraScriptEditor >> defaultLayout [

	^ SpBoxLayout newVertical
		spacing: 5;
		add: toolbar expand: false;
		add: script;
		yourself
]

{ #category : 'private' }
HeraScriptEditor >> hasChanged [

	^ originalScript ~= self text asString
]

{ #category : 'hera - api' }
HeraScriptEditor >> heraPresenterAt: aPresenterName ifAbsent: absentBlock [

	| mapping |
	mapping := Dictionary new
		add: 'Script' -> script;
		add: 'Save' -> saveButton;
		add: 'Cancel' -> cancelButton;
		yourself.
	^ mapping at: aPresenterName ifAbsent: absentBlock
]

{ #category : 'api' }
HeraScriptEditor >> highlight: aStepMethodItem [

	script removeAllTextSegmentDecorations.
	(self rangesOfStepsDefinedBy: aStepMethodItem stepMethod) do: [ :range | | decorator |
		decorator := SpTextPresenterDecorator new
			highlightColor: Hera settings syntaxTheme referencedStepBackgroundColor;
			underlineColor: Color transparent;
			interval: (range first to: range last + 1).
		script addTextSegmentDecoration: decorator ]
]

{ #category : 'private' }
HeraScriptEditor >> iconFor: aLintIssue [
	"Tint a copy of the icon, because the original icon is shared with other Pharo tools."

	| icon |
	icon := self iconNamed: aLintIssue iconName.
	^ aLintIssue iconColor
		ifNil: [ icon ]
		ifNotNil: [ :iconColor | icon collectColors: [ :each | iconColor alpha: each alpha ] ]
]

{ #category : 'initialization' }
HeraScriptEditor >> initializePresenters [

	modelChangedInProgress := false.
	self initializeToolbar.
	script := self newText
		addStyle: 'featureText';
		yourself
]

{ #category : 'initialization' }
HeraScriptEditor >> initializeToolbar [

	saveButton := self newButton
		help: 'Save';
		iconName: #accept;
		action: [ self save ];
		yourself.
	cancelButton := self newButton
		help: 'Cancel';
		iconName: #cancel;
		action: [ self cancel ];
		yourself.
	toolbar := (self instantiate: HeraToolbar)
		beAlignedAtEnd;
		addButton: saveButton;
		addButton: cancelButton
]

{ #category : 'private - menus' }
HeraScriptEditor >> installContextMenu [

	script
		actionsWith: [ :rootGroup |
			self
				addRunMenuGroupTo: rootGroup;
				addScriptMenuGroupTo: rootGroup ]
]

{ #category : 'test api' }
HeraScriptEditor >> isCancelButtonEnabled [

	^ cancelButton isEnabled
]

{ #category : 'test api' }
HeraScriptEditor >> isDebugButtonEnabled [

	^ debugButton isEnabled
]

{ #category : 'test api' }
HeraScriptEditor >> isRunButtonEnabled [

	^ runButton isEnabled
]

{ #category : 'test api' }
HeraScriptEditor >> isSaveButtonEnabled [

	^ saveButton isEnabled
]

{ #category : 'test api' }
HeraScriptEditor >> isStepByStepButtonEnabled [

	^ stepByStepButton isEnabled
]

{ #category : 'private' }
HeraScriptEditor >> lintWarnings [

	^ HeraLinter new
		acceptanceTest: self acceptanceTest;
		lint: ast;
		warnings
]

{ #category : 'initialization' }
HeraScriptEditor >> modelChanged [

	| text hasModel |
	modelChangedInProgress := true.
	hasModel := self model ifNil: [ false ] ifNotNil: [ :model | model isEditable ].
	script enabled: hasModel.
	saveButton enabled: false.
	cancelButton enabled: false.
	self model
		ifNil: [ self text: '' ]
		ifNotNil: [
			text := self model richScript.
			self
				text: text;
				selectionInterval: (text size + 1 to: text size + 1) ].
	originalScript := self text copy asString.
	modelChangedInProgress := false
]

{ #category : 'private' }
HeraScriptEditor >> parser [

	^ parser ifNil: [ parser := HeraParser new ]
]

{ #category : 'private' }
HeraScriptEditor >> rangesOfStepsDefinedBy: aStepMethod [
	"Answer the ranges of the steps, without their data tables, data trees, and doc strings."

	| scriptString |
	(self model isNil or: [ ast isNil ]) ifTrue: [ ^ #() ].
	scriptString := script text asString.
	^ (HeraStepReferenceCollector new
		acceptanceTest: self acceptanceTest;
		stepMethod: aStepMethod;
		stepNodesIn: ast) collect: [ :stepNode | | endOfLine |
			endOfLine := scriptString indexOf: Character cr startingAt: stepNode start ifAbsent: [ scriptString size + 1 ].
			stepNode start to: endOfLine - 1 ]
]

{ #category : 'actions' }
HeraScriptEditor >> runScenario [

	| caretPosition astNode |
	self hasChanged ifTrue: [
		self inform: 'Please save the script first.'.
		^ self ].
	caretPosition := script selectionInterval first.
	astNode := HeraTextBasedAstSearcher new
		textPosition: caretPosition;
		beForSearchingScenario;
		visit: ast.
	(astNode isNil or: [ astNode isScenarioNode not ]) ifTrue: [ ^ self ].
	runScenarioBlock value: astNode
]

{ #category : 'actions' }
HeraScriptEditor >> save [

	self hasChanged ifFalse: [ ^ self ].
	self submit: script text
]

{ #category : 'api' }
HeraScriptEditor >> selectionInterval: anInterval [

	script selectionInterval: anInterval
]

{ #category : 'test api' }
HeraScriptEditor >> setCaretAt: caretPosition [

	script takeKeyboardFocus.
	self selectionInterval: (caretPosition to: caretPosition - 1)
]

{ #category : 'initialization' }
HeraScriptEditor >> setupAfterOpening [

	script withAdapterDo: [ :textAdapter |
		textAdapter widget
			withTextSegmentIcons;
			withLineNumbers.
		textAdapter widget textArea editingMode: HeraEditingMode new ].
	self modelChanged
]

{ #category : 'private' }
HeraScriptEditor >> showParseError [

	| decorator error |
	error := parser parseError.
	decorator := SpTextPresenterDecorator new.
	"decorator highlightColor: Color red."
	decorator underlineColor: Color red.
	decorator title: error messageText.
	decorator icon: (self iconNamed: #halt).
	decorator iconBlock: [ :seg| seg ].
	decorator interval: (error start to: error end + 1).
	script removeAllTextSegmentDecorations.
	script addTextSegmentDecoration: decorator
]

{ #category : 'private' }
HeraScriptEditor >> showWarnings [

	| decorator warnings |
	script removeAllTextSegmentDecorations.
	ast ifNil: [ ^ self ].
	warnings := self lintWarnings.
	warnings ifEmpty: [ ^ self ].
	warnings do: [ :warning |
		decorator := SpTextPresenterDecorator new.
		"nil is not a valid underline color. A red underline will be displayed."
		decorator underlineColor: (warning underlineColor ifNil: [ Color transparent ]).
		decorator highlightColor: warning highlightColor.
		decorator title: warning message.
		decorator icon: (self iconFor: warning).
		decorator iconBlock: [ :seg| seg ].
		decorator interval: (warning start to: warning end + 1).
		script addTextSegmentDecoration: decorator ]
]

{ #category : 'actions' }
HeraScriptEditor >> stepScenario [

	| caretPosition astNode |
	self hasChanged ifTrue: [
		self inform: 'Please save the script first.'.
		^ self ].
	caretPosition := script selectionInterval first.
	astNode := HeraTextBasedAstSearcher new
		textPosition: caretPosition;
		beForSearchingScenario;
		visit: ast.
	(astNode isNil or: [ astNode isScenarioNode not ]) ifTrue: [ ^ self ].
	stepScenarioBlock value: astNode
]

{ #category : 'private' }
HeraScriptEditor >> submit: source [

	(self astForScript: source)
		ifNil: [ self showParseError ]
		ifNotNil: [ :featureAstNode |
			submitBlock value: featureAstNode.
			self buildAst: script text asString.
			self showWarnings ]
]

{ #category : 'api' }
HeraScriptEditor >> text [

	^ script text
]

{ #category : 'api' }
HeraScriptEditor >> text: aText [

	script removeAllTextSegmentDecorations.
	script text: aText.
	aText ifEmpty: [ ^ self ].
	self buildAst: aText string.
	self showWarnings
]

{ #category : 'updating' }
HeraScriptEditor >> themeChanged [

	self hasChanged ifTrue: [ ^ self ].
	"A text presenter does not update correctly when only the attributes of the text change.
	 See https://github.com/pharo-project/pharo/issues/19912
	 So lets force a change:"
	self text: '' asText.
	self model ifNotNil: [ :model | self text: model richScript ]
]

{ #category : 'actions' }
HeraScriptEditor >> toggleLineComment [
	"Edit the text area directly, instead of setting a new text, to keep the scroll position and to support undo."

	script withAdapterDo: [ :textAdapter | | textArea toggler |
		textArea := textAdapter widget textArea.
		textArea canChangeText ifTrue: [
			toggler := HeraLineCommentToggler new
				text: textArea text
				selection: textArea selectionInterval.
			textArea
				replaceFrom: toggler start to: toggler end + 1 with: toggler replacement;
				selectFrom: toggler newSelection first to: toggler newSelection last ] ]
]

{ #category : 'test api' }
HeraScriptEditor >> undoLastEdit [

	script withAdapterDo: [ :textAdapter | textAdapter widget textArea editor undo ]
]

{ #category : 'private' }
HeraScriptEditor >> updateAfterScriptChange [

	| enabled |
	modelChangedInProgress ifTrue: [ ^ self ].
	enabled := self hasChanged.
	saveButton enabled: enabled.
	cancelButton enabled: enabled
]

{ #category : 'updating' }
HeraScriptEditor >> updatePresenter [

	"Do not send #modelChanged because the adapter of the script text presenter does not exist yet."
]

{ #category : 'api' }
HeraScriptEditor >> updateWarnings [

	self showWarnings
]

{ #category : 'api' }
HeraScriptEditor >> whenBrowseReferencesDo: aBlock [

	browseReferencesBlock := aBlock
]

{ #category : 'api' }
HeraScriptEditor >> whenDebugScenarioDo: aBlock [

	debugScenarioBlock := aBlock
]

{ #category : 'api' }
HeraScriptEditor >> whenOpenStepDo: aBlock [

	openStepBlock := aBlock
]

{ #category : 'api' }
HeraScriptEditor >> whenRunScenarioDo: aBlock [

	runScenarioBlock := aBlock
]

{ #category : 'api' }
HeraScriptEditor >> whenStepScenarioDo: aBlock [

	stepScenarioBlock := aBlock
]

{ #category : 'api' }
HeraScriptEditor >> whenSubmitDo: aBlock [

	submitBlock := aBlock
]
