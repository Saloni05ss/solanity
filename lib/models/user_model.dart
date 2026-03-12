import 'package:cloud_firestore/cloud_firestore.dart';
class UserModel {
  final String uid;
  final String email;
  final String username;
  final String fullName;
  final String bio;
  final String profilePicUrl;
  final List<String> followers;
  final List<String> following;
  final bool isPrivate;
  final bool twoStepVerification; // ← new ✅
  final DateTime? createdAt;

// Constructor with named parameters and required fields. A constructor is a special function that runs when you create an object and gives initial values to its variables.

//we know final variables must be initialised so when object of the class will be created then this constructor will assign the values to the variables

/*constructor works like when we do like
UserModel user = UserModel(
  uid: "123",
  email: "test@gmail.com",
  username: "saloni",
  fullName: "Saloni Nanda",
  bio: "",
  profilePicUrl: "",
  followers: [],
  following: [],
  isPrivate: false,
  twoStepVerification: true,
);

then memory allocated for each and construcor assigns this.uid = "123" and all

returns the reference user where the object is created and stored containing all variables and their values. So when we do user.uid then it will return "123" and so on for other variables.

we can create object without constructor but in that case variables must be nullable
but all are final variables so that there must be initialised first so we have to use constructor.

object without constructor
class Person {
  String? name;
  int? age;
}

Person p = Person();
here when we create object of Person class then all variables are null but we can assign values to them later like
p.name = "Saloni";
p.age = 22;

overally
without constructor we can create object but variables must be nullable and we can assign values to them later but with constructor we can assign values at the time of object creation and variables are final so they must be initialised at the time of object creation.
*/
  UserModel({
    required this.uid,
    required this.email,
    required this.username,
    required this.fullName,
    required this.bio,
    required this.profilePicUrl,
    required this.followers,
    required this.following,
    required this.isPrivate,
    required this.twoStepVerification, 
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    /*here factory is a constructor
    normally constructor used to create a object automatically but factory constructor used when we want to do some processing before creating object.

    here data is coming from firebase in the form of map and we want to convert that map into object of UserModel class so we are using factory constructor
    */
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      username: map['username'] ?? '',
      fullName: map['fullName'] ?? '',
      bio: map['bio'] ?? '',
      profilePicUrl: map['profilePicUrl'] ?? '',
      followers: List<String>.from(map['followers'] ?? []),
      following: List<String>.from(map['following'] ?? []),
      isPrivate: map['isPrivate'] ?? false,
      twoStepVerification: map['twoStepVerification'] ?? false, 
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    //this function is used to convert object of UserModel class into map so that we can store it in firebase
    return {
      'uid': uid,
      'email': email,
      'username': username,
      'fullName': fullName,
      'bio': bio,
      'profilePicUrl': profilePicUrl,
      'followers': followers,
      'following': following,
      'isPrivate': isPrivate,
      'twoStepVerification': twoStepVerification,
      'createdAt': createdAt,
    };
  }
}