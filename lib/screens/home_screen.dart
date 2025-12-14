import 'package:flutter/material.dart';
import '../repository.dart';
import '../models.dart';
import 'add_item_screen.dart';
import 'borrow_list_screen.dart';
import 'login_screen.dart';
import 'admin_dashboard.dart';
import 'request_status_screen.dart';
import 'profile_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final User user;
  HomeScreen({required this.user});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _showAllItems = false;

  @override
  void initState() {
    super.initState();
    repo.addListener(_onRepo);
  }

  

  void _onRepo() => setState(() {});

  @override
  void dispose() {
    repo.removeListener(_onRepo);
    super.dispose();
  }

  Widget _buildHomeContent() {
    final isAdmin = widget.user.role == UserRole.admin;
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome section
            Card(
              color: Colors.blue.shade50,
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, ${widget.user.name}! 👋',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue.shade700),
                    ),
                    SizedBox(height: 4),
                    Text(
                      isAdmin ? 'Admin Mode' : 'Resident Mode',
                      style: TextStyle(fontSize: 12, color: Colors.blue.shade600),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // Admin Dashboard button
            if (isAdmin)
              ElevatedButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminDashboard())),
                icon: Icon(Icons.dashboard),
                label: Text('Admin Dashboard'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple.shade600,
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            if (isAdmin) SizedBox(height: 20),

            // Items header
            Text(
              'Available Items',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
            ),
            SizedBox(height: 12),

            // Items list (collapsible)
            if (repo.items.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Text('No items available', style: TextStyle(color: Colors.grey.shade600)),
                ),
              )
            else ...[
              Builder(builder: (context) {
                final displayed = _showAllItems ? repo.items : repo.items.take(3).toList();
                return Column(
                  children: [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: displayed.length,
                      itemBuilder: (context, index) {
                        final it = displayed[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            leading: Icon(Icons.inventory_2, color: Colors.blue.shade600, size: 32),
                            title: Text(it.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            subtitle: Text(
                              'Available: ${it.quantity}',
                              style: TextStyle(
                                color: it.quantity > 0 ? Colors.green.shade600 : Colors.red.shade600,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: isAdmin
                                ? IconButton(
                                    icon: Icon(Icons.edit, color: Colors.blue.shade600),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => AddItemScreen(editItem: it)),
                                      );
                                    },
                                  )
                                : ElevatedButton(
                                    onPressed: it.quantity > 0
                                        ? () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(builder: (_) => BorrowListScreen()),
                                            );
                                          }
                                        : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: it.quantity > 0 ? Colors.blue.shade600 : Colors.grey.shade400,
                                    ),
                                    child: Text('Request', style: TextStyle(color: Colors.white)),
                                  ),
                          ),
                        );
                      },
                    ),

                    // See more / Show less
                    if (repo.items.length > 3)
                      TextButton(
                        onPressed: () => setState(() => _showAllItems = !_showAllItems),
                        child: Text(_showAllItems ? 'Show less' : 'See more'),
                      ),
                  ],
                );
              }),
            ],

            SizedBox(height: 20),

            // Recent Requests section below items (admin only)
            if (isAdmin) ...[
              Text(
                'Recent Requests',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
              ),
              SizedBox(height: 12),

              if (repo.requests.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('No requests yet', style: TextStyle(color: Colors.grey.shade600)),
                )
              else
                Column(
                  children: repo.requests.reversed.take(3).map((r) {
                    final isPending = r.status == RequestStatus.pending;
                    final isApproved = r.status == RequestStatus.approved;
                    final isDeclined = r.status == RequestStatus.declined;
                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: ListTile(
                        title: Text(r.borrowerName, style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${r.purpose}\n${r.dateFrom.month}/${r.dateFrom.day}/${r.dateFrom.year} - ${r.dateTo.month}/${r.dateTo.day}/${r.dateTo.year}\nLocation: ${r.place}'),
                        isThreeLine: true,
                        trailing: isPending
                            ? Row(mainAxisSize: MainAxisSize.min, children: [
                                IconButton(
                                  icon: Icon(Icons.check, color: Colors.green.shade600),
                                  onPressed: () {
                                    repo.approveRequest(r.id);
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Request approved'), backgroundColor: Colors.green.shade600));
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.close, color: Colors.red.shade600),
                                  onPressed: () {
                                    repo.declineRequest(r.id);
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Request declined'), backgroundColor: Colors.red.shade600));
                                  },
                                ),
                              ])
                            : Text(isApproved ? 'Approved' : 'Declined', style: TextStyle(color: isApproved ? Colors.green.shade700 : Colors.red.shade700, fontWeight: FontWeight.bold)),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.user.role == UserRole.admin;
    Widget body;
    if (_currentIndex == 0)
      body = _buildHomeContent();
    else if (_currentIndex == 1)
      body = isAdmin ? RequestStatusScreen() : BorrowListScreen();
    else if (_currentIndex == 2 && isAdmin)
      body = AddItemScreen();
    else
      body = ProfileSettingsScreen(user: widget.user);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade600,
        title: Text('Barangay BorrowHub', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 4,
        automaticallyImplyLeading: false,
      ),
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue.shade600,
        unselectedItemColor: Colors.grey.shade600,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: isAdmin ? 'Requests' : 'Request Item',
          ),
          if (isAdmin)
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle),
              label: 'Add Item',
            ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}