import UIKit

var greeting = "Hello, playground"
/*
 1.Closures and its types-
 Non Escaping closure
 Escaping
 2.Protocol usage and demo to show how to use it on classes and achive multiple inheritance using  Protocol

 3.Memory management: ARC, strong/weak references, Retain Cycle

 4.MultiThreadin
 GCD - Grand Central Dispatch
 1.Main thread
  2.Global queues
  3.Custom Queues

 Operation Queue3.Async Await
 SwiftConcunancy - Actor, async let
 */

/// 1.Closures and its types-
/// 1a. Non Escaping closure
func doSomethingNonEscaping(onCompletion: () -> Void) {
    print("Start of NE func")
    onCompletion()
    print("End of NE func")
}
doSomethingNonEscaping {
    print("shortlived closure")
}

func doSomethingEscaping(subject: String, onCompletion: @escaping @Sendable () -> Void) {
    print("Start of Escaping func")
    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
        onCompletion()
    }
    print("End of Escaping func")
}

doSomethingEscaping(subject: "EClosure") {
    print("I outlived my parent!")
}

// 2.Protocol usage and demo to show how to use it on classes and achive multiple inheritance using  Protocol
class Vehicle {
    var make: String
    var year: Int
    
    init(make: String, year: Int) {
        self.make = make
        self.year = year
    }
}
protocol CarProtocol: Vehicle {
    var numberOfDoors: Int { get }
    var carType: String { get }
}
protocol EngineTypeProtocol: Vehicle {
    var engineType: String { get }
}

class IceCar: Vehicle, CarProtocol, EngineTypeProtocol {
    var numberOfDoors: Int
    var carType: String
    var engineType: String
    
    init(make: String, year: Int, numberOfDoors: Int, carType: String, engineType: String) {
        self.numberOfDoors = numberOfDoors
        self.carType = carType
        self.engineType = engineType
        super.init(make: make, year: year)
    }
}

var tacoma = IceCar(make: "Toyota", year: 2017, numberOfDoors: 4, carType: "IceTruck", engineType: "ICE")

// 3.Memory management: ARC, strong/weak references, Retain Cycle
class Student {
    var name: String
    var major: Major?
    init(name: String, major: Major?) {
        self.name = name
        self.major = major
        print("Student is Initialized")
    }
}
class Major {
    var areaOfStudy: String
   weak var owner: Student?
    init(areaOfStudy: String, owner: Student? ) {
        self.areaOfStudy = areaOfStudy
        self.owner = owner
        print("Student Major is Initialized")
    }
    deinit {
        print("Student Major is Deinitialized")
    }
}

var student1: Student? = Student(name: "Johnny", major: nil)// 0 + 1 = 1
var student2 = student1 //1+1 = 2

weak var student3 = student1 //weak/strong refrence

student1 = nil //2-1 = 1

student2 = nil // 1 - 1 = 2 memory will be freed
student3 = nil  // 0


//4.MultiThreadin
//GCD - Grand Central Dispatch
//1.Main thread
DispatchQueue.main.async {
    print("This is the Main thread")
    print(Thread.isMainThread)
}
// 2.Global queues

// 3.Custom Queues
//serial queue
let serialQueue = DispatchQueue(label: "com.example.serialQueue")
serialQueue.async {
    print("Starting Job 1 of 3")
    print("Job 1 of 3 finished")
}
serialQueue.async {
    print("Starting Job 2 of 3")
    print("Job 2 of 3 finished")
}
serialQueue.async {
    print("Starting Job 3 of 3")
    print("Job 3 of 3 finished")
}
// Concurrent queue
let concurrentQueue = DispatchQueue(label: "com.example.concurrentQueue", attributes: .concurrent)

concurrentQueue.async {
    print("Starting Concurrent Job 1 of 3")
    print("Concurrent Job 1 of 3 finished")
}
concurrentQueue.async {
    print("Starting Concurrent Job 2 of 3")
    print("Concurrent Job 2 of 3 finished")
}
concurrentQueue.async {
    print("Concurrent Job 3 of 3 finished")
}
DispatchQueue.global(qos: .userInitiated).async {
    
}




// 1. GCD Example
DispatchQueue.global(qos: .userInitiated).async {
    
    let result = "Calculated Big Mad Data Things!"
    
    DispatchQueue.main.async {
        let myResultString = result
        print("Updated on Main Thread: \(myResultString)")
    }
}

// 2. OperationQueue Example

let schoolQueue = OperationQueue()

let payFeesTask = BlockOperation {
    print("Step 1: Processing Tuition Fees")
}

let enrollTask = BlockOperation {
    print("Step 2: Enrolling Student in Classes")
}

let issueIDTask = BlockOperation {
    print("Step 3: Generating Student ID Card")
}

issueIDTask.addDependency(enrollTask)
enrollTask.addDependency(payFeesTask)

schoolQueue.maxConcurrentOperationCount = 2
schoolQueue.addOperations([payFeesTask, enrollTask, issueIDTask], waitUntilFinished: true)

print("All tasks are done, student is ready for school! Yaaaaay!")

// The MainActor!
@MainActor
func fetchStudentProfile(id: String) async throws -> String {
    return "Profile Data for Student \(id)"
}

// 1. Sequential Execution
Task {
    let studentA = try? await fetchStudentProfile(id: "101")
    let studentB = try? await fetchStudentProfile(id: "102")
}

// 2. Parallel Execution
Task {
    async let profile1 = fetchStudentProfile(id: "201")
    async let profile2 = fetchStudentProfile(id: "202")
    
    let (res1, res2) = try await (profile1, profile2)
}


// Thread safety using actor
actor StudentRecordManager {
    var studentName: String
    private(set) var gpa: Double = 4.0
    
    init(name: String) {
        self.studentName = name
    }
    
    func updateGPA(newGrade: Double) async {
        self.gpa = newGrade
        print("GPA updated for \(studentName)")
    }
}
