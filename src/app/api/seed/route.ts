import { NextResponse } from 'next/server';
import { supabase } from '@/lib/db';

// Default permissions for each role
const ROLE_PERMISSIONS = {
  'Master Admin': {
    dashboard_view: true, pos_access: true, sales_view: true, sales_create: true, sales_edit: true, sales_delete: true, sales_return: true,
    purchases_view: true, purchases_create: true, purchases_edit: true, purchases_delete: true,
    inventory_view: true, inventory_create: true, inventory_edit: true, inventory_delete: true, inventory_adjust: true,
    customers_view: true, customers_create: true, customers_edit: true, customers_delete: true,
    suppliers_view: true, suppliers_create: true, suppliers_edit: true, suppliers_delete: true,
    accounting_view: true, accounting_create: true, accounting_edit: true, accounting_delete: true,
    reports_view: true, reports_export: true, cash_register: true, cash_adjust: true,
    expenses_view: true, expenses_create: true, expenses_edit: true, expenses_delete: true,
    branches_view: true, branches_manage: true, stock_transfer: true,
    settings_view: true, settings_edit: true, print_templates: true,
    users_view: true, users_create: true, users_edit: true, users_delete: true, users_permissions: true,
    activity_logs: true,
  },
  'Admin': {
    dashboard_view: true, pos_access: true, sales_view: true, sales_create: true, sales_edit: true, sales_delete: true, sales_return: true,
    purchases_view: true, purchases_create: true, purchases_edit: true, purchases_delete: true,
    inventory_view: true, inventory_create: true, inventory_edit: true, inventory_delete: true, inventory_adjust: true,
    customers_view: true, customers_create: true, customers_edit: true, customers_delete: true,
    suppliers_view: true, suppliers_create: true, suppliers_edit: true, suppliers_delete: true,
    accounting_view: true, accounting_create: true, accounting_edit: true, accounting_delete: true,
    reports_view: true, reports_export: true, cash_register: true, cash_adjust: true,
    expenses_view: true, expenses_create: true, expenses_edit: true, expenses_delete: true,
    branches_view: true, branches_manage: false, stock_transfer: true,
    settings_view: true, settings_edit: false, print_templates: false,
    users_view: true, users_create: true, users_edit: true, users_delete: false, users_permissions: false,
    activity_logs: true,
  },
  'Manager': {
    dashboard_view: true, pos_access: true, sales_view: true, sales_create: true, sales_edit: true, sales_delete: false, sales_return: true,
    purchases_view: true, purchases_create: true, purchases_edit: true, purchases_delete: false,
    inventory_view: true, inventory_create: true, inventory_edit: true, inventory_delete: false, inventory_adjust: true,
    customers_view: true, customers_create: true, customers_edit: true, customers_delete: false,
    suppliers_view: true, suppliers_create: true, suppliers_edit: true, suppliers_delete: false,
    accounting_view: true, accounting_create: true, accounting_edit: true, accounting_delete: false,
    reports_view: true, reports_export: true, cash_register: true, cash_adjust: true,
    expenses_view: true, expenses_create: true, expenses_edit: true, expenses_delete: false,
    branches_view: true, branches_manage: false, stock_transfer: true,
    settings_view: true, settings_edit: false, print_templates: false,
    users_view: true, users_create: false, users_edit: false, users_delete: false, users_permissions: false,
    activity_logs: true,
  },
  'Staff': {
    dashboard_view: true, pos_access: true, sales_view: true, sales_create: true, sales_edit: false, sales_delete: false, sales_return: false,
    purchases_view: true, purchases_create: true, purchases_edit: false, purchases_delete: false,
    inventory_view: true, inventory_create: false, inventory_edit: true, inventory_delete: false, inventory_adjust: false,
    customers_view: true, customers_create: true, customers_edit: true, customers_delete: false,
    suppliers_view: true, suppliers_create: false, suppliers_edit: false, suppliers_delete: false,
    accounting_view: true, accounting_create: false, accounting_edit: false, accounting_delete: false,
    reports_view: true, reports_export: false, cash_register: true, cash_adjust: false,
    expenses_view: true, expenses_create: false, expenses_edit: false, expenses_delete: false,
    branches_view: false, branches_manage: false, stock_transfer: false,
    settings_view: false, settings_edit: false, print_templates: false,
    users_view: false, users_create: false, users_edit: false, users_delete: false, users_permissions: false,
    activity_logs: false,
  },
  'Seller': {
    dashboard_view: true, pos_access: true, sales_view: true, sales_create: true, sales_edit: false, sales_delete: false, sales_return: false,
    purchases_view: false, purchases_create: false, purchases_edit: false, purchases_delete: false,
    inventory_view: true, inventory_create: false, inventory_edit: false, inventory_delete: false, inventory_adjust: false,
    customers_view: true, customers_create: true, customers_edit: false, customers_delete: false,
    suppliers_view: false, suppliers_create: false, suppliers_edit: false, suppliers_delete: false,
    accounting_view: false, accounting_create: false, accounting_edit: false, accounting_delete: false,
    reports_view: false, reports_export: false, cash_register: true, cash_adjust: false,
    expenses_view: false, expenses_create: false, expenses_edit: false, expenses_delete: false,
    branches_view: false, branches_manage: false, stock_transfer: false,
    settings_view: false, settings_edit: false, print_templates: false,
    users_view: false, users_create: false, users_edit: false, users_delete: false, users_permissions: false,
    activity_logs: false,
  },
  'Viewer': {
    dashboard_view: true, pos_access: false, sales_view: true, sales_create: false, sales_edit: false, sales_delete: false, sales_return: false,
    purchases_view: true, purchases_create: false, purchases_edit: false, purchases_delete: false,
    inventory_view: true, inventory_create: false, inventory_edit: false, inventory_delete: false, inventory_adjust: false,
    customers_view: true, customers_create: false, customers_edit: false, customers_delete: false,
    suppliers_view: true, suppliers_create: false, suppliers_edit: false, suppliers_delete: false,
    accounting_view: true, accounting_create: false, accounting_edit: false, accounting_delete: false,
    reports_view: true, reports_export: false, cash_register: false, cash_adjust: false,
    expenses_view: true, expenses_create: false, expenses_edit: false, expenses_delete: false,
    branches_view: true, branches_manage: false, stock_transfer: false,
    settings_view: false, settings_edit: false, print_templates: false,
    users_view: false, users_create: false, users_edit: false, users_delete: false, users_permissions: false,
    activity_logs: false,
  },
};

export async function POST() {
  try {
    console.log('Seeding database...');

    // Check if already seeded (for products only)
    const { count } = await supabase
      .from('products')
      .select('*', { count: 'exact', head: true });

    const hasProducts = count && count > 0;

    if (!hasProducts) {
      // Create audit_logs table entry to ensure table exists
      const testLogEntry = {
        entity_type: 'system',
        entity_id: 'seed-init',
        action: 'create',
        description: 'Database initialization',
        user_name: 'System',
      };
      
      const { error: logError } = await supabase
        .from('audit_logs')
        .insert([testLogEntry]);
      
      if (logError) {
        console.log('Audit logs table might not exist, will be created on first log');
      } else {
        console.log('Audit logs table verified');
      }

      // Create default categories
      const categories = ['Beverages', 'Electronics', 'Grocery', 'Fashion', 'Other'];
      for (const cat of categories) {
        await supabase.from('categories').insert([{ name: cat }]);
      }

      // Create initial products
      const products = [
        { 
          name: 'Premium Coffee Beans', 
          sku: 'CF-001', 
          category: 'Beverages', 
          unit: 'kg', 
          purchasePrice: 12.0, 
          salePrice: 22.0, 
          stock: 45, 
          minStock: 10,
          imageUrl: 'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=400&h=300&fit=crop'
        },
        { 
          name: 'Organic Green Tea', 
          sku: 'GT-002', 
          category: 'Beverages', 
          unit: 'box', 
          purchasePrice: 5.0, 
          salePrice: 8.5, 
          stock: 120, 
          minStock: 20,
          imageUrl: 'https://images.unsplash.com/photo-1564890369478-c89ca6d9cde9?w=400&h=300&fit=crop'
        },
        { 
          name: 'Dark Chocolate 70%', 
          sku: 'CH-003', 
          category: 'Grocery', 
          unit: 'pcs', 
          purchasePrice: 1.5, 
          salePrice: 3.0, 
          stock: 8, 
          minStock: 15,
          imageUrl: 'https://images.unsplash.com/photo-1548907040-4baa42d10919?w=400&h=300&fit=crop'
        },
        { 
          name: 'Himalayan Salt', 
          sku: 'SL-004', 
          category: 'Grocery', 
          unit: 'kg', 
          purchasePrice: 3.0, 
          salePrice: 6.0, 
          stock: 30, 
          minStock: 5,
          imageUrl: 'https://images.unsplash.com/photo-1518110925495-5fe2fda0442c?w=400&h=300&fit=crop'
        },
      ];
      
      for (const product of products) {
        const { error } = await supabase.from('products').insert([product]);
        if (error) {
          console.error('Error inserting product:', product.name, error);
          if (error.message?.includes('imageUrl') || error.message?.includes('column')) {
            const { imageUrl, ...productWithoutImage } = product;
            await supabase.from('products').insert([productWithoutImage]);
            console.log('Inserted product without imageUrl:', product.name);
          }
        } else {
          console.log('Inserted product:', product.name);
        }
      }

      // Create initial customers
      const customers = [
        { name: 'John Doe', phone: '0123456789', email: 'john@example.com', due: 50.0 },
        { name: 'Jane Smith', phone: '0987654321', due: 0 },
      ];
      for (const customer of customers) {
        await supabase.from('customers').insert([customer]);
      }

      // Create initial suppliers
      const suppliers = [
        { name: 'Global Foods Ltd', contact: '0111222333', balance: 1200 },
      ];
      for (const supplier of suppliers) {
        await supabase.from('suppliers').insert([supplier]);
      }

      // Create default settings
      const { data: existingSettings } = await supabase
        .from('app_settings')
        .select('id')
        .single();
      
      if (!existingSettings) {
        await supabase.from('app_settings').insert([{
          id: 'default-settings',
          shopName: 'Dokan Enterprise',
          shopAddress: '123 Business Avenue, Suite 100, City Center',
          shopContact: '+880 1234 567890',
          shopBio: 'Premium Quality - Retail & Wholesale',
          shopServices: 'Smartphones - Laptops - CCTV - Electronics Accessories - Repairing',
        }]);
      }
    } else {
      console.log('Database already has products, skipping product seed');
    }

    // ============================================
    // ALWAYS CREATE/UPDATE USERS - IMPORTANT!
    // ============================================
    console.log('Checking/Creating users...');
    const { data: existingMasterAdmin } = await supabase
      .from('app_users')
      .select('id')
      .eq('role', 'Master Admin')
      .single();

    if (!existingMasterAdmin) {
      // Create Master Admin user (The Creator/Owner)
      await supabase.from('app_users').insert([{
        name: 'Master Admin',
        role: 'Master Admin',
        username: 'master',
        email: 'mdshantosarker353@gmail.com',
        password: '#shant0s#',
        isActive: true,
        permissions: ROLE_PERMISSIONS['Master Admin'],
      }]);
      console.log('Created Master Admin user');
    }

    // Check if Admin already exists
    const { data: existingAdmin } = await supabase
      .from('app_users')
      .select('id')
      .eq('username', 'admin')
      .single();

    if (!existingAdmin) {
      // Create default Admin user
      await supabase.from('app_users').insert([{
        name: 'Admin',
        role: 'Admin',
        username: 'admin',
        password: 'admin123',
        isActive: true,
        permissions: ROLE_PERMISSIONS['Admin'],
      }]);
      console.log('Created Admin user');
    }

    // Create sample users for other roles (optional - for testing)
    const sampleUsers = [
      { name: 'Demo Manager', role: 'Manager', username: 'manager', password: 'manager123', permissions: ROLE_PERMISSIONS['Manager'] },
      { name: 'Demo Staff', role: 'Staff', username: 'staff', password: 'staff123', permissions: ROLE_PERMISSIONS['Staff'] },
      { name: 'Demo Seller', role: 'Seller', username: 'seller', password: 'seller123', permissions: ROLE_PERMISSIONS['Seller'] },
      { name: 'Demo Viewer', role: 'Viewer', username: 'viewer', password: 'viewer123', permissions: ROLE_PERMISSIONS['Viewer'] },
    ];

    for (const user of sampleUsers) {
      const { data: existingUser } = await supabase
        .from('app_users')
        .select('id')
        .eq('username', user.username)
        .single();
      
      if (!existingUser) {
        await supabase.from('app_users').insert([{
          name: user.name,
          role: user.role,
          username: user.username,
          password: user.password,
          isActive: true,
          permissions: user.permissions,
        }]);
        console.log(`Created ${user.role} user`);
      }
    }

    return NextResponse.json({ message: 'Database seeded successfully with all user roles' });
  } catch (error) {
    console.error('Seed error:', error);
    return NextResponse.json({ error: 'Failed to seed database', details: String(error) }, { status: 500 });
  }
}
