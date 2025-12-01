import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../models/post_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // SỬA: Chỉ định rõ bucket name (lấy từ log cũ của bạn) để tránh lỗi 404
  final FirebaseStorage _storage = FirebaseStorage.instanceFor(
      bucket: 'gs://thuchanhtuan5-85cbf.firebasestorage.app'
  );

  Stream<List<Post>> getPostsStream() {
    return _db
        .collection('posts')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Post.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> createPost({
    required String description,
    required XFile imageFile,
    required String userId,
    required String userEmail,
  }) async {
    try {
      // Đọc dữ liệu ảnh
      Uint8List fileBytes = await imageFile.readAsBytes();

      String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      Reference storageRef = _storage.ref().child('post_images/$fileName');

      // Upload
      SettableMetadata metadata = SettableMetadata(contentType: 'image/jpeg');
      UploadTask uploadTask = storageRef.putData(fileBytes, metadata);

      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      // Tạo object Post
      Post newPost = Post(
        id: '',
        userId: userId,
        userEmail: userEmail,
        description: description,
        imageUrl: downloadUrl,
        timestamp: DateTime.now(),
      );

      // Lưu vào Firestore
      await _db.collection('posts').add(newPost.toMap());

    } catch (e) {
      // In lỗi ra console để debug nếu cần
      print("Lỗi chi tiết: $e");
      throw Exception('Lỗi khi đăng bài: $e');
    }
  }
}