class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.name,
    required this.category,
    required this.priceBrl,
    required this.priceUsd,
    required this.summary,
    required this.specs,
  });

  final String id;
  final String name;
  final String category;
  final double priceBrl;
  final double priceUsd;
  final String summary;
  final List<String> specs;

  double priceFor(String currency) =>
      currency.toUpperCase() == 'USD' ? priceUsd : priceBrl;

  String formattedPrice(String currency) {
    final isUsd = currency.toUpperCase() == 'USD';
    final value = priceFor(currency).toStringAsFixed(2);
    return isUsd ? 'US\$ $value' : 'R\$ ${value.replaceAll('.', ',')}';
  }
}

const List<CatalogItem> sampleCatalogItems = [
  CatalogItem(
    id: '1',
    name: 'Notebook Dev Pro 16',
    category: 'Computadores',
    priceBrl: 8499.90,
    priceUsd: 1699.90,
    summary: 'Item fictício de catálogo usado para demonstrar path params (:id), query params (?currency) e RouterOutlet aninhado.',
    specs: [
      '32 GB RAM',
      'SSD NVMe 1 TB',
      'Tela 16 pol. QHD',
      'Teclado Retroiluminado',
    ],
  ),
  CatalogItem(
    id: '2',
    name: 'Monitor Ultrawide 34 QHD',
    category: 'Monitores',
    priceBrl: 2899.00,
    priceUsd: 579.00,
    summary: 'Item fictício de catálogo usado para demonstrar troca de parâmetros sem desmontar o shell.',
    specs: ['3440 × 1440 px', '144 Hz IPS', 'USB-C 90 W', 'Suporte Ergonômico'],
  ),
  CatalogItem(
    id: '3',
    name: 'Teclado Mecânico Low-Profile',
    category: 'Periféricos',
    priceBrl: 649.50,
    priceUsd: 129.90,
    summary: 'Item fictício de catálogo usado para testar rotas filhas (/details) e resolução upward do CoreModule.',
    specs: [
      'Switches Táteis',
      'Layout ABNT2',
      'Bluetooth + USB-C',
      'Chassi em Alumínio',
    ],
  ),
];
