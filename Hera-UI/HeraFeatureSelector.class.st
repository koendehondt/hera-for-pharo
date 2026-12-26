Class {
	#name : 'HeraFeatureSelector',
	#superclass : 'SpPresenter',
	#instVars : [
		'addAcceptanceTestClassButton',
		'addFeatureButton',
		'browseStepsButton',
		'classesAndFeatures',
		'scope',
		'featureSelectionChangedBlock',
		'runSelectedFeaturesButton',
		'runAllFeaturesButton',
		'stepSelectedFeaturesButton',
		'debugSelectedFeaturesButton',
		'saveFeaturesButton',
		'documentationButton',
		'browseButton',
		'toolbar',
		'tags'
	],
	#category : 'Hera-UI-Feature Browser',
	#package : 'Hera-UI',
	#tag : 'Feature Browser'
}

{ #category : 'initialization' }
HeraFeatureSelector >> acceptanceTestClassItems [

	| items |
	items := self scope allForBrowsing collect: [ :each |
		HeraAcceptanceTestClassItem new acceptanceTestClass: each ].
	items sort: [ :some :other | some nameInBrowser < other nameInBrowser ].
	^ items
]

{ #category : 'actions' }
HeraFeatureSelector >> addAcceptanceTestClass [

	| dialog modal acceptanceTestClass |
	dialog := HeraAcceptanceTestClassCreationDialog new.
	modal := dialog openModal.
	modal isCancelled ifTrue: [ ^ self ].
	acceptanceTestClass := dialog classCreator createClass.
	self scope addClass: acceptanceTestClass.
	self updateClassesAndFeaturesAfterAddingClass: acceptanceTestClass
]

{ #category : 'private - menus' }
HeraFeatureSelector >> addBrowseGroupTo: parentGroup [
	
		parentGroup addGroupWith: [ :group |
			group
				beDisplayedAsGroup;
				addActionWith: [ :action |
					action	
						name: 'Browse';
						description: 'Browse the selected class or feature.';
						shortcutKey: $b meta;
						actionEnabled: [ self hasSingleSelection ];
						action: [ self browseSelectionInClassesAndFeatures ] ];
				addActionWith: [ :action |
					action	
						name: 'Open in Feature Browser';
						description: 'Open the acceptance classes in another Feature Browser.';
						shortcutKey: $f meta;
						actionEnabled: [ self hasSelection ];
						action: [ self openFeatureBrowserOnSelectedAcceptanceTestClasses ] ]]
]

{ #category : 'actions' }
HeraFeatureSelector >> addFeature [

	| name featureMethod |
	name := [ self
		request: 'Please enter the name of the feature.'
		initialAnswer: 'My awesome feature'
		title: 'New Feature' ]
		on: SpCancelledInteractionError do: [ ^ self ].
	featureMethod := classesAndFeatures selectedItem addFeatureNamed: name.
	self updateClassesAndFeaturesAfterAddingFeatureMethod: featureMethod
]

{ #category : 'private - menus' }
HeraFeatureSelector >> addManagementMenuGroupTo: parentGroup [

	parentGroup
		addActionWith: [ :action |
			action
				name: 'New acceptance test class…';
				description: 'Add a new class to hold features.';
				shortcutKey: $n meta;
				action: [ self addAcceptanceTestClass ] ];
		addActionWith: [ :action |
			action
				name: 'New feature…';
				description: 'Add a new feature.';
				shortcutKey: $n meta shift;
				action: [ self addFeature ];
				actionEnabled: [ self hasSingleSelection ] ];
		addActionWith: [ :action |
			action		
				name: 'Remove';
				description: 'Remove the selected class or feature.';
				actionEnabled: [ self hasSingleSelection ];
				action: [ self removeSelectionInClassesAndFeatures ] ]
]

{ #category : 'private - menus' }
HeraFeatureSelector >> addRunMenuGroupTo: parentGroup [

		parentGroup addGroupWith: [ :group |
			group
				beDisplayedAsGroup;
				addActionWith: [ :action |
					action		
						name: 'Run';
						description: 'Run selected features';
						shortcutKey: $r meta;
						actionEnabled: [ self hasSelection ];
						action: [ self runSelectedFeatures ] ];
				addActionWith: [ :action |
					action		
						name: 'Step';
						description: 'Run selected features step by step';
						shortcutKey: $r meta shift;
						actionEnabled: [ self hasSelection ];
						action: [ self stepSelectedFeatures ] ];
				addActionWith: [ :action |
					action		
						name: 'Debug';
						description: 'Run selected features in debug mode';
						shortcutKey: $d meta;
						actionEnabled: [ self hasSelection ];
						action: [ self debugSelectedFeatures ] ] ]
]

{ #category : 'actions' }
HeraFeatureSelector >> browseSelectionInClassesAndFeatures [

	classesAndFeatures selectedItem browse
]

{ #category : 'actions' }
HeraFeatureSelector >> browseSteps [

	(self instantiate: HeraStepBrowser)
		scope: self scope;
		open
]

{ #category : 'initialization' }
HeraFeatureSelector >> connectPresenters [

	classesAndFeatures
		children: [ :item | item subitems ];
		display: [ :item | item nameInBrowser ];
		whenSelectionChangedDo: [ :selection | self featureSelectionChanged ].
	self installContextMenu
]

{ #category : 'actions' }
HeraFeatureSelector >> debugSelectedFeatures [

	self withScenarioFilterDo: [ :filter |
		(self instantiate: HeraRunner)
			open;
			debugScope: self runnerScopeForSelectedFeatures filteredBy: filter ]
]

{ #category : 'layout' }
HeraFeatureSelector >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		spacing: 5;
		add: toolbar height: 24;
		add: classesAndFeatures;
		yourself
]

{ #category : 'test api' }
HeraFeatureSelector >> displayedTreeItems [

	| items |
	items := classesAndFeatures roots collect: [ :each |
		each nameInBrowser -> ((classesAndFeatures childrenFor: each) collect: #nameInBrowser) ].
	^ items asArray
]

{ #category : 'private' }
HeraFeatureSelector >> featureSelectionChanged [

	featureSelectionChangedBlock value: classesAndFeatures selectedItem.
	self updateAfterSelectionChange
]

{ #category : 'layout' }
HeraFeatureSelector >> globalToolbar [

	^ SpBoxLayout newLeftToRight
		spacing: 10;
		add: addAcceptanceTestClassButton expand: false;
		add: addFeatureButton expand: false;
		add: browseStepsButton expand: false;
		add: browseButton expand: false;
		add: self newGroupSpacer expand: false;
		add: runSelectedFeaturesButton expand: false;
		add: stepSelectedFeaturesButton expand: false;
		add: debugSelectedFeaturesButton expand: false;
		add: runAllFeaturesButton expand: false;
		add: tags;
		add: self newGroupSpacer expand: false;
		add: saveFeaturesButton expand: false;
		add: documentationButton expand: false;
		yourself
]

{ #category : 'private' }
HeraFeatureSelector >> hasSelectedFeature [

	^ classesAndFeatures selectedItem isMemberOf: HeraFeatureMethodItem
]

{ #category : 'private' }
HeraFeatureSelector >> hasSelection [

	^ classesAndFeatures selectedItems isNotEmpty
]

{ #category : 'private' }
HeraFeatureSelector >> hasSingleSelection [

	^ classesAndFeatures selectedItems size = 1
]

{ #category : 'hera - api' }
HeraFeatureSelector >> heraPresenterAt: aPresenterName ifAbsent: absentBlock [

	| mapping |
	mapping := Dictionary new
		add: 'Features' -> classesAndFeatures;
		add: 'Tags' -> tags;
		add: addAcceptanceTestClassButton help -> addAcceptanceTestClassButton;
		add: addFeatureButton help -> addFeatureButton;
		add: browseStepsButton help -> browseStepsButton;
		add: browseButton help -> browseButton;
		add: runSelectedFeaturesButton help -> runSelectedFeaturesButton;
		add: stepSelectedFeaturesButton help -> stepSelectedFeaturesButton;
		add: debugSelectedFeaturesButton help -> debugSelectedFeaturesButton;
		add: runAllFeaturesButton help -> runAllFeaturesButton;
		add: saveFeaturesButton help -> saveFeaturesButton;
		add: documentationButton help -> documentationButton;
		yourself.
	^ mapping at: aPresenterName ifAbsent: absentBlock
]

{ #category : 'initialization' }
HeraFeatureSelector >> initializeGlobalToolbarButtons [

	addAcceptanceTestClassButton := self newButton
		addStyle: 'toolbarButton';
		help: 'Add acceptance test class';
		iconName: #add;
		action: [ self addAcceptanceTestClass ];
		yourself.
	addFeatureButton := self newButton
		addStyle: 'toolbarButton';
		help: 'Add feature';
		icon: (Hera settings iconNamed: #addFeature);
		action: [ self addFeature ];
		yourself.
	browseStepsButton := self newButton
		addStyle: 'toolbarButton';
		help: 'Browse steps';
		icon: (Hera settings iconNamed: #book);
		action: [ self browseSteps ];
		yourself.
	browseButton := self newButton
		addStyle: 'toolbarButton';
		help: 'Browse selected class or feature';
		iconName: #nautilus;
		action: [ self browseSelectionInClassesAndFeatures ];
		yourself.
	runSelectedFeaturesButton := self newButton
		addStyle: 'toolbarButton';
		help: 'Run selected features';
		icon: (Hera settings iconNamed: #run);
		action: [ self runSelectedFeatures ];
		yourself.
	stepSelectedFeaturesButton := self newButton
		addStyle: 'toolbarButton';
		help: 'Step selected features';
		icon: (Hera settings iconNamed: #runAndPause);
		action: [ self stepSelectedFeatures ];
		yourself.
	debugSelectedFeaturesButton := self newButton
		addStyle: 'toolbarButton';
		help: 'Debug selected features';
		iconName: #bug;
		action: [ self debugSelectedFeatures ];
		yourself.
	runAllFeaturesButton := self newButton
		addStyle: 'toolbarButton';
		help: 'Run all features';
		icon: (Hera settings iconNamed: #runAll);
		action: [ self runAllFeatures ];
		yourself.
	tags := self newTextInput
		placeholder: 'Tags';
		yourself.
	saveFeaturesButton := self newButton
		addStyle: 'toolbarButton';
		help: 'Save features';
		icon: (Hera settings iconNamed: #saveFeatures);
		action: [ self saveFeatures ];
		yourself.
	documentationButton := self newButton
		addStyle: 'toolbarButton';
		help: 'Documentation & examples';
		icon: (Hera settings iconNamed: #help);
		action: [ self openDocumentation ];
		yourself
]

{ #category : 'initialization' }
HeraFeatureSelector >> initializePresenters [

	featureSelectionChangedBlock := [ :feaureMethodItem | ].
	self initializeGlobalToolbarButtons.
	self initializeToolbar.
	classesAndFeatures := self newTree beMultipleSelection
]

{ #category : 'initialization' }
HeraFeatureSelector >> initializeToolbar [

	toolbar := self instantiate: HeraToolbar
]

{ #category : 'private - menus' }
HeraFeatureSelector >> installContextMenu [

	classesAndFeatures
		actionsWith: [ :rootGroup |
			self addManagementMenuGroupTo: rootGroup.
			self addRunMenuGroupTo: rootGroup.
			self addBrowseGroupTo: rootGroup ]
]

{ #category : 'test api' }
HeraFeatureSelector >> isAddAcceptanceTestClassButtonEnabled [

	^ addAcceptanceTestClassButton isEnabled
]

{ #category : 'test api' }
HeraFeatureSelector >> isAddFeatureButtonEnabled [

	^ addFeatureButton isEnabled
]

{ #category : 'test api' }
HeraFeatureSelector >> isBrowseStepsButtonEnabled [

	^ browseStepsButton isEnabled
]

{ #category : 'test api' }
HeraFeatureSelector >> isDebugSelectedFeaturesButtonEnabled [

	^ debugSelectedFeaturesButton isEnabled
]

{ #category : 'test api' }
HeraFeatureSelector >> isRunAllFeaturesButtonEnabled [

	^ runAllFeaturesButton isEnabled
]

{ #category : 'test api' }
HeraFeatureSelector >> isRunSelectedFeaturesButtonEnabled [

	^ runSelectedFeaturesButton isEnabled
]

{ #category : 'test api' }
HeraFeatureSelector >> isStepSelectedFeaturesButtonEnabled [

	^ stepSelectedFeaturesButton isEnabled
]

{ #category : 'private' }
HeraFeatureSelector >> newGroupSpacer [

	^ (self instantiate: HeraSpacer)
		addStyle: 'groupSpacer';
		yourself
]

{ #category : 'actions' }
HeraFeatureSelector >> openDocumentation [

	self application openDocumentation
]

{ #category : 'actions' }
HeraFeatureSelector >> openFeatureBrowserOnSelectedAcceptanceTestClasses [

	| acceptanceTestClasses |
	acceptanceTestClasses := (classesAndFeatures selectedItems collect: [ :each | each acceptanceTestClass ]) asSet.
	self application openFeatureBrowserOnScope: (HeraScope new addClasses: acceptanceTestClasses)
]

{ #category : 'actions' }
HeraFeatureSelector >> removeSelectionInClassesAndFeatures [

	| selectedItem |
	selectedItem := classesAndFeatures selectedItem.
	(self confirm: selectedItem removalConfirmationQuestion) ifFalse: [ ^ self ].
	selectedItem removeFromScope: self scope.
	selectedItem remove.
	self updateClassesAndFeatures
]

{ #category : 'actions' }
HeraFeatureSelector >> runAllFeatures [

	^ self withScenarioFilterDo: [ :filter |
		(self instantiate: HeraRunner)
			open;
			runScope: self scope asRunnerScope filteredBy: filter;
			yourself ]
]

{ #category : 'actions' }
HeraFeatureSelector >> runSelectedFeatures [

	self withScenarioFilterDo: [ :filter |
		(self instantiate: HeraRunner)
			open;
			runScope: self runnerScopeForSelectedFeatures filteredBy: filter ]
]

{ #category : 'private' }
HeraFeatureSelector >> runnerScopeForSelectedFeatures [

	| acceptanceTests selectedItems |
	selectedItems := classesAndFeatures selection selectedItems.
	selectedItems ifEmpty: [ ^ self scope asRunnerScope ].
	acceptanceTests := selectedItems flatCollect: [ :each | each acceptanceTests ].
	^ HeraRunnerScope withAll: acceptanceTests
]

{ #category : 'actions' }
HeraFeatureSelector >> saveFeatures [
	"Let the user select a root folder and save all features in separate .feature files, organized in folders per acceptance test class."

	| folderReference |
	folderReference := self application newOpenFile 
		title: 'Choose a folder to save the features';
		beOpenDirectory;
		openModal.
	folderReference ifNil: [ ^ self ].
	HeraFeatureExporter new
		scope: self scope;
		exportFeaturesTo: folderReference
]

{ #category : 'private' }
HeraFeatureSelector >> scenarioFilter [
	"Signal a HeraTagExpressionError when the tag expression is not valid."

	^ tags text trimBoth
		ifEmpty: [ HeraNoFilter new ]
		ifNotEmpty: [ :tagExpression | HeraTagFilter for: tagExpression ]
]

{ #category : 'accessing' }
HeraFeatureSelector >> scope [

	^ scope ifNil: [ scope := HeraScope default ]
]

{ #category : 'accessing' }
HeraFeatureSelector >> scope: aScope [

	scope := aScope
]

{ #category : 'test api' }
HeraFeatureSelector >> selectAcceptanceTestClassNamed: classNameInBrowser [

	| items classIndex |
	items := self displayedTreeItems.
	classIndex := classesAndFeatures roots detectIndex: [ :classItem | classItem nameInBrowser = classNameInBrowser ].
	self selectPaths: { { classIndex } }
]

{ #category : 'test api' }
HeraFeatureSelector >> selectFeature: featureTitle in: classNameInBrowser [

	| items classIndex featureIndex |
	items := self displayedTreeItems.
	classIndex := classesAndFeatures roots detectIndex: [ :classItem | classItem nameInBrowser = classNameInBrowser ].
	featureIndex := (classesAndFeatures childrenFor: (classesAndFeatures roots at: classIndex)) detectIndex: [ :featureItem | featureItem nameInBrowser = featureTitle ].
	self selectPaths: { { classIndex . featureIndex } }
]

{ #category : 'test api' }
HeraFeatureSelector >> selectPaths: pathArray [

	^ classesAndFeatures selectPaths: pathArray
]

{ #category : 'accessing' }
HeraFeatureSelector >> selectedItem [

	^ classesAndFeatures selectedItem
]

{ #category : 'initialization' }
HeraFeatureSelector >> setupAfterOpening [

	classesAndFeatures 
		roots: self acceptanceTestClassItems;
		expandAll.
	self updateAfterSelectionChange
]

{ #category : 'actions' }
HeraFeatureSelector >> stepSelectedFeatures [

	self withScenarioFilterDo: [ :filter |
		(self instantiate: HeraRunner)
			open;
			stepScope: self runnerScopeForSelectedFeatures filteredBy: filter ]
]

{ #category : 'private' }
HeraFeatureSelector >> updateAfterSelectionChange [

	| hasSelection |
	addFeatureButton enabled: self hasSingleSelection.
	hasSelection := self hasSelection.
	browseButton enabled: hasSelection.
	runSelectedFeaturesButton enabled: hasSelection.
	stepSelectedFeaturesButton enabled: hasSelection.
	debugSelectedFeaturesButton enabled: hasSelection
]

{ #category : 'private' }
HeraFeatureSelector >> updateClassesAndFeatures [

	classesAndFeatures
		roots: self acceptanceTestClassItems;
		expandAll
]

{ #category : 'private' }
HeraFeatureSelector >> updateClassesAndFeaturesAfterAddingClass: acceptanceTestClass [

	self flag: 'Brute force update for now. Better: insert acceptanceTestClass.'.
	self updateClassesAndFeatures.
	classesAndFeatures selection selectItem: (HeraAcceptanceTestClassItem new acceptanceTestClass: acceptanceTestClass)
]

{ #category : 'private' }
HeraFeatureSelector >> updateClassesAndFeaturesAfterAddingFeatureMethod: featureMethod [

	self flag: 'Brute force update for now. Better: insert featureMethod.'.
	self updateClassesAndFeatures.
	classesAndFeatures selection selectItem: (HeraFeatureMethodItem new acceptanceTestClass: featureMethod methodClass; featureMethodSelector: featureMethod selector)
]

{ #category : 'api' }
HeraFeatureSelector >> whenFeatureSelectionChangedDo: aBlock [

	featureSelectionChangedBlock := aBlock
]

{ #category : 'private' }
HeraFeatureSelector >> withScenarioFilterDo: aBlock [
	"Evaluate the block with the scenario filter. When the tag expression is not valid, inform the user instead."

	| filter |
	filter := [ self scenarioFilter ]
		on: HeraTagExpressionError
		do: [ :error |
			self inform: 'The tag expression is not valid. ' , error messageText.
			^ nil ].
	^ aBlock value: filter
]
