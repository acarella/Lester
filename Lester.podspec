Pod::Spec.new do |s|
  s.name             = 'Lester'
  s.version          = '1.0.0'
  s.summary          = 'An in-app network traffic inspector for iOS and macOS.'
  s.description      = <<-DESC
    Lester is a lightweight, drop-in network traffic inspector built with SwiftUI.
    Think Charles Proxy or Proxyman, but living inside your app. Intercept, inspect,
    search, and export every HTTP request your app makes — right from a built-in
    inspector view.
  DESC

  s.homepage         = 'https://github.com/acarella/Lester'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Antonio Carella' => 'acarella' }
  s.source           = { :git => 'https://github.com/acarella/Lester.git', :tag => s.version.to_s }

  s.ios.deployment_target = '17.0'
  s.osx.deployment_target = '14.0'

  s.swift_version = '5.9'

  s.source_files = 'Sources/Lester/**/*.{swift}'

  s.frameworks = 'Foundation', 'SwiftUI'
end
