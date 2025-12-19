import 'package:flutter/material.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Profile data - will be updated when user edits profile
  String _name = 'John Doe';
  String _email = 'john.doe@example.com';
  String _phone = '+1 (555) 123-4567';
  String _dob = 'January 1, 1990';
  String _bloodType = 'O+';
  String _emergencyContact = 'Emergency Services - 108';
  String _doctor = 'Dr. Sarah Smith';
  String _insurance = 'HealthCare Plus Insurance';
  String _insuranceId = 'HC-123456789';

  void _updateProfile(Map<String, String> updatedData) {
    setState(() {
      _name = updatedData['name'] ?? _name;
      _email = updatedData['email'] ?? _email;
      _phone = updatedData['phone'] ?? _phone;
      _dob = updatedData['dob'] ?? _dob;
      _bloodType = updatedData['bloodType'] ?? _bloodType;
      _emergencyContact = updatedData['emergencyContact'] ?? _emergencyContact;
      _doctor = updatedData['doctor'] ?? _doctor;
      _insurance = updatedData['insurance'] ?? _insurance;
      _insuranceId = updatedData['insuranceId'] ?? _insuranceId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1419),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1F26),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Profile Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1F26),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    // Profile Picture
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _email,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: () async {
                        final result = await Navigator.push<Map<String, String>>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(
                              initialData: {
                                'name': _name,
                                'email': _email,
                                'phone': _phone,
                                'dob': _dob,
                                'bloodType': _bloodType,
                                'emergencyContact': _emergencyContact,
                                'doctor': _doctor,
                                'insurance': _insurance,
                                'insuranceId': _insuranceId,
                              },
                            ),
                          ),
                        );
                        if (result != null) {
                          _updateProfile(result);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Edit Profile'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Personal Information
              _buildSectionTitle('Personal Information'),
              const SizedBox(height: 10),
              _buildInfoCard(
                icon: Icons.phone,
                title: 'Phone Number',
                subtitle: _phone,
                onTap: () {},
              ),
              const SizedBox(height: 10),
              _buildInfoCard(
                icon: Icons.cake,
                title: 'Date of Birth',
                subtitle: _dob,
                onTap: () {},
              ),
              const SizedBox(height: 10),
              _buildInfoCard(
                icon: Icons.bloodtype,
                title: 'Blood Type',
                subtitle: _bloodType,
                onTap: () {},
              ),
              const SizedBox(height: 10),
              _buildInfoCard(
                icon: Icons.emergency,
                title: 'Emergency Contact',
                subtitle: _emergencyContact,
                onTap: () {},
              ),
              const SizedBox(height: 20),

              // Medical Information
              _buildSectionTitle('Medical Information'),
              const SizedBox(height: 10),
              _buildInfoCard(
                icon: Icons.medical_services,
                title: 'Primary Care Physician',
                subtitle: _doctor,
                onTap: () {},
              ),
              const SizedBox(height: 10),
              _buildInfoCard(
                icon: Icons.local_hospital,
                title: 'Insurance Provider',
                subtitle: _insurance,
                onTap: () {},
              ),
              const SizedBox(height: 10),
              _buildInfoCard(
                icon: Icons.badge,
                title: 'Insurance ID',
                subtitle: _insuranceId,
                onTap: () {},
              ),
              const SizedBox(height: 20),

              // Health Stats
              _buildSectionTitle('Health Statistics'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.favorite,
                      value: '72',
                      label: 'BPM',
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.thermostat,
                      value: '98.6',
                      label: '°F',
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.monitor_weight,
                      value: '70',
                      label: 'kg',
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F26),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.blue, size: 24),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Colors.white70,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F26),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

