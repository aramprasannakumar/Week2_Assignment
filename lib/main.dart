import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: ExpenseApp()));

class Expense {
  Expense(this.title, this.amount);
  final String title;
  final double amount;
}

class ExpenseApp extends StatefulWidget {
  const ExpenseApp({super.key});

  @override
  State<ExpenseApp> createState() => _ExpenseAppState();
}

class _ExpenseAppState extends State<ExpenseApp> {
  final List<Expense> expenses = [];
  final title = TextEditingController();
  final amount = TextEditingController();
  int page = 0;

  @override
  void dispose() {
    title.dispose();
    amount.dispose();
    super.dispose();
  }

  void addExpense() {
    final value = double.tryParse(amount.text.trim());
    if (title.text.trim().isEmpty || value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a title and valid amount')),
      );
      return;
    }
    setState(() {
      expenses.add(Expense(title.text.trim(), value));
      page = 0;
    });
    title.clear();
    amount.clear();
  }

  Widget dashboard() {
    final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);
    return Center(
      child: Text(
        'Total Spent\n₹${total.toStringAsFixed(2)}\n${expenses.length} expenses',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 28),
      ),
    );
  }

  Widget addForm() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          TextField(
            controller: amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Amount'),
          ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: addExpense, child: const Text('Save')),
        ],
      ),
    );
  }

  Widget history() {
    if (expenses.isEmpty) return const Center(child: Text('No expenses yet'));
    return ListView.builder(
      itemCount: expenses.length,
      itemBuilder: (_, i) => ListTile(
        title: Text(expenses[i].title),
        subtitle: Text('₹${expenses[i].amount.toStringAsFixed(2)}'),
        trailing: IconButton(
          icon: const Icon(Icons.delete),
          onPressed: () => setState(() => expenses.removeAt(i)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const names = ['Dashboard', 'Add Expense', 'History'];
    return Scaffold(
      appBar: AppBar(title: Text(names[page])),
      body: [dashboard(), addForm(), history()][page],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: page,
        onTap: (i) => setState(() => page = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: 'Add'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'History'),
        ],
      ),
    );
  }
}
