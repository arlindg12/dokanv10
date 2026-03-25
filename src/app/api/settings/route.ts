import { NextResponse } from 'next/server';
import { supabase } from '@/lib/db';

export async function GET() {
  try {
    const { data, error } = await supabase
      .from('app_settings')
      .select('*')
      .limit(1)
      .single();

    if (error) {
      console.error('Fetch settings error:', error);
      // Return default settings
      return NextResponse.json({
        id: 'default',
        shopName: 'Dokan',
        shopLogo: '',
        shopBannerImage: '',
        shopAddress: '',
        shopPhone: '',
        shopEmail: '',
        shopWebsite: '',
        shopBio: '',
        shopServices: '',
        taxId: '',
        registrationNo: '',
        openingHours: '',
        facebookUrl: '',
        instagramUrl: '',
        whatsappNumber: '',
        youtubeUrl: '',
        bankName: '',
        bankAccountName: '',
        bankAccountNumber: '',
        bankBranch: '',
        loadingText: 'Loading...',
        currency: 'BDT',
        currencySymbol: '৳',
        taxRate: 0,
        taxEnabled: false,
        allowWalkInCustomer: true,
      });
    }

    console.log('GET settings - raw data:', data);
    console.log('GET settings - allowWalkInCustomer from DB:', data.allowWalkInCustomer);

    return NextResponse.json({
      id: data.id,
      shopName: data.shopName || 'Dokan',
      shopLogo: data.shopLogo || '',
      shopBannerImage: data.shopBannerImage || '',
      shopAddress: data.shopAddress || '',
      shopPhone: data.shopContact || '',
      shopEmail: data.shopEmail || '',
      shopWebsite: data.website || '',
      shopBio: data.shopBio || '',
      shopServices: data.shopServices || '',
      taxId: data.taxId || '',
      registrationNo: data.registrationNo || '',
      openingHours: data.openingHours || '',
      facebookUrl: data.facebook || '',
      instagramUrl: data.instagram || '',
      whatsappNumber: data.whatsapp || '',
      youtubeUrl: data.youtubeUrl || '',
      bankName: data.bankName || '',
      bankAccountName: data.bankAccountName || '',
      bankAccountNumber: data.bankAccountNumber || '',
      bankBranch: data.bankBranch || '',
      loadingText: data.loadingText || 'Loading...',
      currency: data.currency || 'BDT',
      currencySymbol: data.currencySymbol || '৳',
      taxRate: data.taxRate || 0,
      taxEnabled: data.taxEnabled || false,
      allowWalkInCustomer: data.allowWalkInCustomer === true,
    });
  } catch (error) {
    console.error('Fetch settings error:', error);
    return NextResponse.json({
      id: 'default',
      shopName: 'Dokan',
      shopLogo: '',
      shopBannerImage: '',
      shopAddress: '',
      shopPhone: '',
      shopEmail: '',
      shopWebsite: '',
      shopBio: '',
      shopServices: '',
      taxId: '',
      registrationNo: '',
      openingHours: '',
      facebookUrl: '',
      instagramUrl: '',
      whatsappNumber: '',
      youtubeUrl: '',
      bankName: '',
      bankAccountName: '',
      bankAccountNumber: '',
      bankBranch: '',
      loadingText: 'Loading...',
      currency: 'BDT',
      currencySymbol: '৳',
      taxRate: 0,
      taxEnabled: false,
      allowWalkInCustomer: true,
    });
  }
}

export async function PUT(request: Request) {
  try {
    const body = await request.json();
    
    console.log('PUT settings - received body:', body);
    console.log('PUT settings - allowWalkInCustomer to save:', body.allowWalkInCustomer);

    // Only include fields that exist in the Supabase table
    const updateData: Record<string, any> = {
      id: 'default-settings',
    };
    
    // Add only defined values
    if (body.shopName !== undefined) updateData.shopName = body.shopName;
    if (body.shopLogo !== undefined) updateData.shopLogo = body.shopLogo;
    if (body.shopAddress !== undefined) updateData.shopAddress = body.shopAddress;
    if (body.shopPhone !== undefined) updateData.shopContact = body.shopPhone;
    if (body.shopEmail !== undefined) updateData.shopEmail = body.shopEmail;
    if (body.shopWebsite !== undefined) updateData.website = body.shopWebsite;
    if (body.shopBio !== undefined) updateData.shopBio = body.shopBio;
    if (body.shopServices !== undefined) updateData.shopServices = body.shopServices;
    if (body.taxId !== undefined) updateData.taxId = body.taxId;
    if (body.openingHours !== undefined) updateData.openingHours = body.openingHours;
    if (body.currencySymbol !== undefined) updateData.currencySymbol = body.currencySymbol;
    if (body.receiptFooter !== undefined) updateData.receiptFooter = body.receiptFooter;
    if (body.invoiceNote !== undefined) updateData.invoiceNote = body.invoiceNote;
    if (body.facebookUrl !== undefined) updateData.facebook = body.facebookUrl;
    if (body.instagramUrl !== undefined) updateData.instagram = body.instagramUrl;
    if (body.whatsappNumber !== undefined) updateData.whatsapp = body.whatsappNumber;
    if (body.youtubeUrl !== undefined) updateData.youtubeUrl = body.youtubeUrl;
    if (body.shopBannerImage !== undefined) updateData.shopBannerImage = body.shopBannerImage;
    if (body.registrationNo !== undefined) updateData.registrationNo = body.registrationNo;
    if (body.bankName !== undefined) updateData.bankName = body.bankName;
    if (body.bankAccountName !== undefined) updateData.bankAccountName = body.bankAccountName;
    if (body.bankAccountNumber !== undefined) updateData.bankAccountNumber = body.bankAccountNumber;
    if (body.bankBranch !== undefined) updateData.bankBranch = body.bankBranch;
    if (body.loadingText !== undefined) updateData.loadingText = body.loadingText;
    
    // Always add allowWalkInCustomer
    if (body.allowWalkInCustomer !== undefined) {
      updateData.allowWalkInCustomer = body.allowWalkInCustomer;
    }

    console.log('PUT settings - updateData to save:', updateData);

    // Try update first with WHERE clause
    const { data: updateResult, error: updateError } = await supabase
      .from('app_settings')
      .update(updateData)
      .eq('id', 'default-settings')
      .select()
      .single();

    let data = updateResult;
    let error = updateError;

    // If no rows updated, try upsert
    if (error || !data) {
      console.log('Update failed, trying upsert...', error);
      const { data: upsertResult, error: upsertError } = await supabase
        .from('app_settings')
        .upsert(updateData, { onConflict: 'id' })
        .select()
        .single();
      
      data = upsertResult;
      error = upsertError;
    }

    if (error) {
      console.error('PUT settings - Supabase error:', error);
      throw error;
    }
    
    console.log('PUT settings - data from Supabase after save:', data);
    
    // Return properly formatted response with allowWalkInCustomer
    const responseData = {
      id: data.id,
      shopName: data.shopName || 'Dokan',
      shopLogo: data.shopLogo || '',
      shopBannerImage: data.shopBannerImage || '',
      shopAddress: data.shopAddress || '',
      shopPhone: data.shopContact || '',
      shopEmail: data.shopEmail || '',
      shopWebsite: data.website || '',
      shopBio: data.shopBio || '',
      shopServices: data.shopServices || '',
      taxId: data.taxId || '',
      registrationNo: data.registrationNo || '',
      openingHours: data.openingHours || '',
      facebookUrl: data.facebook || '',
      instagramUrl: data.instagram || '',
      whatsappNumber: data.whatsapp || '',
      youtubeUrl: data.youtubeUrl || '',
      bankName: data.bankName || '',
      bankAccountName: data.bankAccountName || '',
      bankAccountNumber: data.bankAccountNumber || '',
      bankBranch: data.bankBranch || '',
      loadingText: data.loadingText || 'Loading...',
      currency: data.currency || 'BDT',
      currencySymbol: data.currencySymbol || '৳',
      taxRate: data.taxRate || 0,
      taxEnabled: data.taxEnabled || false,
      allowWalkInCustomer: data.allowWalkInCustomer === true,
    };
    
    console.log('PUT settings - returning response:', responseData);
    return NextResponse.json(responseData);
  } catch (error) {
    console.error('Update settings error:', error);
    return NextResponse.json({ error: 'Failed to update settings' }, { status: 500 });
  }
}
