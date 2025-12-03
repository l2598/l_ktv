
class Artist {
  final String id;
  final String name;
  final String? avatar;
  final String? avatarUrl;
  final String? bio;
  final String? description;
  final String? gender;
  final String? birthplace;
  final String? birthday;
  final String? constellation;
  final String? nationality;
  final String? height;
  final String? weight;
  final String? bloodType;
  final String? agency;
  final String? company;
  final String? debutYear;
  final String? musicPlatform;
  final String? pinyin;
  final String? firstLetter;
  final String? genre;
  final int songCount;
  final int albumCount;
  final int hotScore;
  final bool isFavorite;

  Artist({
    required this.id,
    required this.name,
    this.avatar,
    this.avatarUrl,
    this.bio,
    this.description,
    this.gender,
    this.birthplace,
    this.birthday,
    this.constellation,
    this.nationality,
    this.height,
    this.weight,
    this.bloodType,
    this.agency,
    this.company,
    this.debutYear,
    this.musicPlatform,
    this.pinyin,
    this.firstLetter,
    this.genre,
    this.songCount = 0,
    this.albumCount = 0,
    this.hotScore = 0,
    this.isFavorite = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar': avatar,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'description': description,
      'gender': gender,
      'birthplace': birthplace,
      'birthday': birthday,
      'constellation': constellation,
      'nationality': nationality,
      'height': height,
      'weight': weight,
      'bloodType': bloodType,
      'agency': agency,
      'company': company,
      'debutYear': debutYear,
      'musicPlatform': musicPlatform,
      'pinyin': pinyin,
      'firstLetter': firstLetter,
      'genre': genre,
      'songCount': songCount,
      'albumCount': albumCount,
      'hotScore': hotScore,
      'isFavorite': isFavorite,
    };
  }

  factory Artist.fromJson(Map<String, dynamic> json) {
    return Artist(
      id: json['id'],
      name: json['name'],
      avatar: json['avatar'],
      avatarUrl: json['avatarUrl'],
      bio: json['bio'],
      description: json['description'],
      gender: json['gender'],
      birthplace: json['birthplace'],
      birthday: json['birthday'],
      constellation: json['constellation'],
      nationality: json['nationality'],
      height: json['height'],
      weight: json['weight'],
      bloodType: json['bloodType'],
      agency: json['agency'],
      company: json['company'],
      debutYear: json['debutYear'],
      musicPlatform: json['musicPlatform'],
      pinyin: json['pinyin'],
      firstLetter: json['firstLetter'],
      genre: json['genre'],
      songCount: json['songCount'] ?? 0,
      albumCount: json['albumCount'] ?? 0,
      hotScore: json['hotScore'] ?? 0,
      isFavorite: json['isFavorite'] ?? false,
    );
  }

  Artist copyWith({
    String? id,
    String? name,
    String? avatar,
    String? avatarUrl,
    String? bio,
    String? description,
    String? gender,
    String? birthplace,
    String? birthday,
    String? constellation,
    String? nationality,
    String? height,
    String? weight,
    String? bloodType,
    String? agency,
    String? company,
    String? debutYear,
    String? musicPlatform,
    String? pinyin,
    String? firstLetter,
    String? genre,
    int? songCount,
    int? albumCount,
    int? hotScore,
    bool? isFavorite,
  }) {
    return Artist(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      description: description ?? this.description,
      gender: gender ?? this.gender,
      birthplace: birthplace ?? this.birthplace,
      birthday: birthday ?? this.birthday,
      constellation: constellation ?? this.constellation,
      nationality: nationality ?? this.nationality,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      bloodType: bloodType ?? this.bloodType,
      agency: agency ?? this.agency,
      company: company ?? this.company,
      debutYear: debutYear ?? this.debutYear,
      musicPlatform: musicPlatform ?? this.musicPlatform,
      pinyin: pinyin ?? this.pinyin,
      firstLetter: firstLetter ?? this.firstLetter,
      genre: genre ?? this.genre,
      songCount: songCount ?? this.songCount,
      albumCount: albumCount ?? this.albumCount,
      hotScore: hotScore ?? this.hotScore,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}