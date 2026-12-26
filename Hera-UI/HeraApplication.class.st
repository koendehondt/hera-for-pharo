Class {
	#name : 'HeraApplication',
	#superclass : 'SpApplication',
	#category : 'Hera-UI-Core',
	#package : 'Hera-UI',
	#tag : 'Core'
}

{ #category : 'private' }
HeraApplication >> defaulStylesheetSTON [

	"The failed and error background colors are the same as the text colors used by HeraTextReporter."
	"Note that the .resultCount style is useless because it does not work"
	^ '.application [
			.resultCount [ Font { #color: #white } ],
			.total [ Geometry { #width: 50, #hResizing: false }, Draw { #backgroundColor: #white} ],
			.passed [ Geometry { #width: 50, #hResizing: false }, Draw { #backgroundColor: #009900 } ],
			.failed [ Geometry { #width: 50, #hResizing: false }, Draw { #backgroundColor: #FE9900 } ],
			.error [ Geometry { #width: 50, #hResizing: false }, Draw { #backgroundColor: #FE0000 } ],
			.runButton [ Geometry { #hResizing: false }, Container { #borderColor: #transparent, #borderWidth: 1 } ],
			.activeButton [ Container { #borderColor: #darkGray } ],
			.toolbarButton [ Geometry { #width: 40, #minHeight: 28, #hResizing: false } ],
			.runnerButton [ Geometry { #width: 30, #minHeight: 28, #hResizing: false } ],
			.groupSpacer [ Geometry { #width: 10, #hResizing: false } ],
			.buttonSpacer [ Geometry { #width: 30, #hResizing: false } ],
			.stepTypeCheckBox [ Geometry { #width: 60, #hResizing: false } ],
			.stepFilterCheckBox [ Geometry { #width: 90, #hResizing: false } ],
			.shortStepFilterCheckBox [ Geometry { #width: 66, #hResizing: false } ],
			.featureText [ Font { #name: EnvironmentFont(#code) } ]
		]'
]

{ #category : 'initialization' }
HeraApplication >> initialize [

	super initialize.
	self addStyleSheetFromString: self defaulStylesheetSTON
]

{ #category : 'running' }
HeraApplication >> newFeatureBrowserOnScope: aScope [

	^ HeraFeatureBrowser new
		scope: aScope;
		application: self;
		yourself
]

{ #category : 'running' }
HeraApplication >> openDocumentation [

	| documentationBrowser |
	documentationBrowser := self openFeatureBrowserOnScope: HeraScope documentation.
	documentationBrowser windowTitle: 'Documentation & Examples'
]

{ #category : 'running' }
HeraApplication >> openFeatureBrowser [

	^ self openFeatureBrowserOnScope: HeraScope default
]

{ #category : 'running' }
HeraApplication >> openFeatureBrowserOnAll [

	^ self openFeatureBrowserOnScope: HeraScope all
]

{ #category : 'running' }
HeraApplication >> openFeatureBrowserOnScope: aScope [

	^ (self newFeatureBrowserOnScope: aScope)
		open;
		yourself
]

{ #category : 'running' }
HeraApplication >> start [
	
	self openFeatureBrowserOnAll
]
