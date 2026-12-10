During Phase 2, I used ChatGPT  for help with SwiftUI code, troubleshooting, and generating custom animal illustrations. I used it to explore features beyond my Phase 1 skills, then tested and revised the suggestions in Xcode.

ChatGPT helped me implement:
- Persistent data: Using @AppStorage and UserDefaults to save pet selections, names, treats, hunger, and lifetime study time.
* Pet customization: Expanding the original single-pet app to include four animals, individual treats, and selectable backgrounds, and generating consistent standing and sleeping illustrations for all four animals.
* Pet animation: Adding randomized idle and walking intervals, horizontal movement, and image flipping to make the animals turn in the direction they walk.

The animation required several rounds of testing. Initial versions moved too continuously or made the animals appear to walk backward without turning. I clarified the behavior I wanted and worked through revisions involving @State, animation modifiers, and asynchronous tasks. I also rejected suggestions that did not fit my design, including card-style layouts and glass-effect navigation. I wanted to keep the interface simple and consistent with the original concept.

Through this process, I developed a better understanding of SwiftUI concepts from class, including state variables, functions, computed properties, enums, conditionals, and reusable views. I also learned how @AppStorage, UserDefaults, and Timer.publish can support app functionality. I became more comfortable recognizing how different parts of the code work together and identifying changes I could make independently.

Overall, AI helped me experiment with features beyond my existing skills, but its suggestions still required testing, troubleshooting, and revision to achieve the results I wanted.
