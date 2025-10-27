import 'package:flutter/material.dart';
import 'package:flutter_listin/products/data/products_box_handler.dart';
import 'package:flutter_listin/products/helpers/enum_order.dart';
import 'package:flutter_listin/products/screens/widgets/product_add_edit_modal.dart';
import '../../listins/models/listin.dart';
import '../model/product.dart';
import 'widgets/product_list_item.dart';

class ProductsScreen extends StatefulWidget {
  final Listin listin;
  const ProductsScreen({super.key, required this.listin});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Product> listaProdutosPlanejados = [];
  List<Product> listaProdutosPegos = [];
  String searchTerm = "";

  OrdemProduto ordem = OrdemProduto.name;
  bool isDecrescente = false;

  bool isPlanejadosExpanded = true;
  bool isPegosExpanded = true;

  bool isGroupedByCategory = false;

  final ProductsBoxHandler _productsBoxHandler = ProductsBoxHandler();

  @override
  void initState() {
    super.initState();
    _abrirBoxEAtualizar();
  }

  Future<void> _abrirBoxEAtualizar() async {
    try {
      await _productsBoxHandler.openBox(widget.listin.id);
      await refresh();
    } catch (e) {
      debugPrint('Erro ao abrir box do Hive: $e');
    }
  }

  @override
  void dispose() {
    _productsBoxHandler.closeBox();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.listin.name),
        centerTitle: false,
        actions: [
          PopupMenuButton(
            itemBuilder: (context) {
              return [
                const PopupMenuItem(
                  value: OrdemProduto.name,
                  child: Text("Ordenar por nome"),
                ),
                const PopupMenuItem(
                  value: OrdemProduto.amount,
                  child: Text("Ordenar por quantidade"),
                ),
                const PopupMenuItem(
                  value: OrdemProduto.price,
                  child: Text("Ordenar por preço"),
                ),
              ];
            },
            onSelected: (value) {
              setState(() {
                if (ordem == value) {
                  isDecrescente = !isDecrescente;
                } else {
                  ordem = value;
                  isDecrescente = false;
                }
              });
              refresh();
            },
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showAddEditModal();
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              decoration: const InputDecoration(
                labelText: "Buscar produto pelo nome",
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  searchTerm = value;
                });
                refresh();
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () {
                return refresh();
              },
              child: ListView(
                children: [
                  Container(
                    padding: const EdgeInsets.only(top: 48, bottom: 32),
                    child: Column(
                      children: [
                        Text(
                          "R\$${_calculateTotalPrice().toStringAsFixed(2)}",
                          style: const TextStyle(fontSize: 52),
                        ),
                        const Text(
                          "total previsto para essa compra",
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ExpansionPanelList(
                    expandedHeaderPadding: const EdgeInsets.all(8),
                    expansionCallback: (panelIndex, isExpanded) {
                      setState(() {
                        isPlanejadosExpanded = !isPlanejadosExpanded;
                      });
                    },
                    children: [
                      ExpansionPanel(
                        isExpanded: isPlanejadosExpanded,
                        canTapOnHeader: true,
                        backgroundColor: Colors.white,
                        headerBuilder: (context, isExpanded) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: ListTile(
                              leading: const Icon(Icons.format_list_bulleted),
                              title: Text(
                                "Planejados (${listaProdutosPlanejados.length})",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: const Text(
                                  "Produtos planejados para esta compra"),
                            ),
                          );
                        },
                        body: Column(
                          children: List.generate(listaProdutosPlanejados.length, (index) {
                            Product produto = listaProdutosPlanejados[index];
                            if (searchTerm.isNotEmpty && !produto.name.toLowerCase().contains(searchTerm.toLowerCase())) {
                              return const SizedBox.shrink();
                            }
                            return ProductListItem(
                              listinId: widget.listin.id,
                              produto: produto,
                              isComprado: false,
                              showModal: showAddEditModal,
                              iconClick: _toggleProductStatus,
                              trailClick: _removeProduct,
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                  ),
                  ExpansionPanelList(
                    expandedHeaderPadding: const EdgeInsets.all(8),
                    expansionCallback: (panelIndex, isExpanded) {
                      setState(() {
                        isPegosExpanded = !isPegosExpanded;
                      });
                    },
                    children: [
                      ExpansionPanel(
                        isExpanded: isPegosExpanded,
                        canTapOnHeader: true,
                        backgroundColor: Colors.white,
                        headerBuilder: (context, isExpanded) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: ListTile(
                              leading: const Icon(Icons.shopping_cart),
                              title: Text(
                                "No carrinho (${listaProdutosPegos.length}) ",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: const Text(
                                  "Produtos que já foram postos no carrinho"),
                            ),
                          );
                        },
                        body: Column(
                          children: List.generate(listaProdutosPegos.length, (index) {
                            Product produto = listaProdutosPegos[index];
                            if (searchTerm.isNotEmpty && !produto.name.toLowerCase().contains(searchTerm.toLowerCase())) {
                              return const SizedBox.shrink();
                            }
                            return ProductListItem(
                              listinId: widget.listin.id,
                              produto: produto,
                              isComprado: true,
                              showModal: showAddEditModal,
                              iconClick: _toggleProductStatus,
                              trailClick: _removeProduct,
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 64),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> refresh() async {
    try {
      List<Product> listProducts = _productsBoxHandler.getProdutcs();
      _filterProducts(listProducts);
    } catch (e) {
      debugPrint('Erro ao atualizar produtos: $e');
    }
  }

  Future<void> _removeProduct(Product produto) async {
    try {
      await _productsBoxHandler.removeProduct(produto);
      await refresh();
    } catch (e) {
      debugPrint('Erro ao remover produto: $e');
    }
  }

  void showAddEditModal({Product? product}) {
    showProductAddEditProductModal(
      context: context,
      onRefresh: refresh,
      product: product,
      productsBoxHandler: _productsBoxHandler,
    );
  }

  Future<void> _toggleProductStatus({required Product produto, required String listinId}) async {
    try {
      produto.isPurchased = !produto.isPurchased;
      await _productsBoxHandler.updateProduct(produto);
      await refresh();
    } catch (e) {
      debugPrint('Erro ao atualizar status do produto: $e');
    }
  }

  _filterProducts(List<Product> listaProdutos) {
    List<Product> tempPlanejados = [];
    List<Product> tempPegos = [];

    for (var produto in listaProdutos) {
      if (produto.isPurchased) {
        tempPegos.add(produto);
      } else {
        tempPlanejados.add(produto);
      }
    }

    setState(() {
      listaProdutosPegos = tempPegos;
      listaProdutosPlanejados = tempPlanejados;
    });
  }

  double _calculateTotalPrice() {
    double total = 0;
    for (Product produto in listaProdutosPegos) {
      if (produto.amount != null && produto.price != null) {
        total += (produto.amount! * produto.price!);
      }
    }
    return total;
  }
}
