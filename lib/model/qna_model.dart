// lib/model/qna_model.dart

import 'dart:convert';

List<QnAModel> qnAModelFromJson(String str) => List<QnAModel>.from(json.decode(str).map((x) => QnAModel.fromJson(x)));

class QnAModel {
  final String? category;
  final String question;
  final String answer;
  final String doctorName;
  final String? hospitalName;
  final String? city;
  final String? speciality; // <<< ADD THIS NEW FIELD

  QnAModel({
    this.category,
    required this.question,
    required this.answer,
    required this.doctorName,
    this.hospitalName,
    this.city,
    this.speciality, // <<< ADD THIS TO THE CONSTRUCTOR
  });

  factory QnAModel.fromJson(Map<String, dynamic> json) => QnAModel(
    category: json["category"],
    question: json["question"],
    answer: json["answer"],
    doctorName: json["doctorName"],
    hospitalName: json["hospitalName"],
    city: json["city"],
    speciality: json["speciality"], // <<< PARSE THE NEW FIELD FROM JSON
  );
}