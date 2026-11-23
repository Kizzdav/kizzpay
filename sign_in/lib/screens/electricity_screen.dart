import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/utils/app_colors.dart';

class ElectricityScreen extends StatefulWidget {
  const ElectricityScreen({super.key});

  @override
  State<ElectricityScreen> createState() => _ElectricityScreenState();
}

class _ElectricityScreenState extends State<ElectricityScreen> {
  final TextEditingController _meterController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  bool _isPrepaid = true;
  int _selectedDisco = 0;

  final List<String> _discos = const [
    'Ikeja Electric',
    'Eko Electric',
    'Abuja Electric',
    'Ibadan Electric',
    'Enugu Electric',
    'Port Harcourt',
    'Kano Electric',
    'Kaduna Electric',
  ];

  final List<int> _quickAmounts = const [1000, 2000, 3000, 5000, 10000, 20000];

  // Sample value. The real minimum depends on the DisCo and your provider.
  static const int _minAmount = 500;

  @override
  void dispose() {
    _meterController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void _onContinue() {
    final meter = _meterController.text.trim();
    final amount = int.tryParse(_amountController.text.trim());

    if (meter.length < 11 || meter.length > 13) {
      _showMessage('Enter a valid meter number (11 to 13 digits)');
      return;
    }
    if (amount == null || amount < _minAmount) {
      _showMessage('Minimum amount is ₦$_minAmount');
      return;
    }

    _showConfirmSheet(meter, amount);
  }

  void _showConfirmSheet(String meter, int amount) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Confirm purchase',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: kText,
                ),
              ),
              const SizedBox(height: 16),
              _summaryRow('Company', _discos[_selectedDisco]),
              _summaryRow('Meter type', _isPrepaid ? 'Prepaid' : 'Postpaid'),
              _summaryRow('Meter number', meter),
              _summaryRow('Amount', '₦$amount'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _showMessage('Demo only: no money was charged yet');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Confirm',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: kText,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: kText),
        title: const Text(
          'Pay Electricity',
          style: TextStyle(color: kText, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _label('Meter type'),
          const SizedBox(height: 10),
          _meterTypeToggle(),
          const SizedBox(height: 22),
          _label('Electricity company'),
          const SizedBox(height: 10),
          _discoChips(),
          const SizedBox(height: 22),
          _label('Meter number'),
          const SizedBox(height: 10),
          _meterField(),
          const SizedBox(height: 22),
          _label('Amount'),
          const SizedBox(height: 10),
          _quickAmountChips(),
          const SizedBox(height: 12),
          _amountField(),
          const SizedBox(height: 28),
          _continueButton(),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: kText,
      ),
    );
  }

  Widget _meterTypeToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _toggleOption('Prepaid', true),
          _toggleOption('Postpaid', false),
        ],
      ),
    );
  }

  Widget _toggleOption(String text, bool prepaid) {
    final selected = _isPrepaid == prepaid;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isPrepaid = prepaid;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? kBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : kText,
            ),
          ),
        ),
      ),
    );
  }

  Widget _discoChips() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: List.generate(_discos.length, (i) {
        final selected = i == _selectedDisco;
        return ChoiceChip(
          label: Text(_discos[i]),
          selected: selected,
          selectedColor: kBlue,
          backgroundColor: Colors.white,
          labelStyle: TextStyle(
            color: selected ? Colors.white : kText,
            fontWeight: FontWeight.w600,
          ),
          onSelected: (_) {
            setState(() {
              _selectedDisco = i;
            });
          },
        );
      }),
    );
  }

  Widget _meterField() {
    return TextField(
      controller: _meterController,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(13),
      ],
      decoration: _fieldDecoration('Enter meter number', Icons.electric_meter),
    );
  }

  Widget _amountField() {
    return TextField(
      controller: _amountController,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (_) {
        setState(() {});
      },
      decoration: _fieldDecoration('Enter amount', Icons.payments_outlined),
    );
  }

  InputDecoration _fieldDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: kBlue),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _quickAmountChips() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _quickAmounts.map((value) {
        final selected = _amountController.text == '$value';
        return ChoiceChip(
          label: Text('₦$value'),
          selected: selected,
          selectedColor: kBlue,
          backgroundColor: Colors.white,
          labelStyle: TextStyle(
            color: selected ? Colors.white : kText,
            fontWeight: FontWeight.w700,
          ),
          onSelected: (_) {
            setState(() {
              _amountController.text = '$value';
            });
          },
        );
      }).toList(),
    );
  }

  Widget _continueButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _onContinue,
        style: ElevatedButton.styleFrom(
          backgroundColor: kBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          'Continue',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}