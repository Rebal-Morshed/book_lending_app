import '../models/book.dart';

const List<Book> mockBooks = [
  Book(
    id: 1,
    title: 'الخيميائي',
    author: 'باولو كويلو',
    category: 'روايات',
    description: 'رواية عن رحلة البحث عن الأحلام وتحقيقها.',
    availableCopies: 5,
  ),
  Book(
    id: 2,
    title: 'مئة عام من العزلة',
    author: 'غابرييل غارسيا ماركيز',
    category: 'روايات',
    description: 'رواية أدبية عن عائلة بوينديا وقرية ماكوندو.',
    availableCopies: 3,
  ),
  Book(
    id: 3,
    title: 'تاريخ العالم',
    author: 'سوزان وايز باور',
    category: 'تاريخ',
    description: 'نظرة عامة على تاريخ الحضارات الإنسانية.',
    availableCopies: 4,
  ),
  Book(
    id: 4,
    title: 'مقدمة في علم الفيزياء',
    author: 'مجموعة مؤلفين',
    category: 'علوم',
    description: 'مقدمة مبسطة إلى المفاهيم الفيزيائية.',
    availableCopies: 2,
  ),
  Book(
    id: 5,
    title: 'العادات الذرية',
    author: 'جيمس كلير',
    category: 'تطوير ذات',
    description: 'كتاب عن بناء العادات الإيجابية وتحسين السلوك.',
    availableCopies: 6,
  ),
  Book(
    id: 6,
    title: 'الأب الغني والأب الفقير',
    author: 'روبرت كيوساكي',
    category: 'تطوير ذات',
    description: 'كتاب يتناول مفاهيم المال والاستثمار.',
    availableCopies: 3,
  ),
];