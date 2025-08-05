module MyModule::CharityDonationTracker {

    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use std::string::String;

    /// Struct representing a charity organization with donation tracking.
    struct Charity has store, key {
        name: String,           // Name of the charity organization
        total_donations: u64,   // Total donations received in APT
        donor_count: u64,       // Number of unique donors
        is_active: bool,        // Whether the charity accepts donations
    }

    /// Struct to track individual donation records for transparency.
    struct DonationRecord has store, key {
        charity_address: address,  // Address of the charity donated to
        total_donated: u64,        // Total amount donated by this donor
        donation_count: u64,       // Number of donations made
    }

    /// Function to register a new charity organization.
    public fun register_charity(charity_owner: &signer, charity_name: String) {
        let charity = Charity {
            name: charity_name,
            total_donations: 0,
            donor_count: 0,
            is_active: true,
        };
        move_to(charity_owner, charity);
    }

    /// Function for users to make donations to a registered charity.
    public fun make_donation(
        donor: &signer, 
        charity_address: address, 
        amount: u64
    ) acquires Charity, DonationRecord {
        let donor_address = signer::address_of(donor);
        
        // Get charity and ensure it's active
        let charity = borrow_global_mut<Charity>(charity_address);
        assert!(charity.is_active, 1); // Error: Charity is not active
        
        // Transfer donation from donor to charity
        let donation = coin::withdraw<AptosCoin>(donor, amount);
        coin::deposit<AptosCoin>(charity_address, donation);
        
        // Update charity statistics
        charity.total_donations = charity.total_donations + amount;
        
        // Track donor record for transparency
        if (exists<DonationRecord>(donor_address)) {
            let donor_record = borrow_global_mut<DonationRecord>(donor_address);
            donor_record.total_donated = donor_record.total_donated + amount;
            donor_record.donation_count = donor_record.donation_count + 1;
        } else {
            // First-time donor
            charity.donor_count = charity.donor_count + 1;
            let donor_record = DonationRecord {
                charity_address,
                total_donated: amount,
                donation_count: 1,
            };
            move_to(donor, donor_record);
        };
    }
}