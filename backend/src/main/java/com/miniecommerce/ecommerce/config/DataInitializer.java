package com.miniecommerce.ecommerce.config;

import com.miniecommerce.ecommerce.model.*;
import com.miniecommerce.ecommerce.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

@Component
@RequiredArgsConstructor
@Slf4j
public class DataInitializer implements CommandLineRunner {

    private final UserRepository userRepository;
    private final ProductRepository productRepository;
    private final CategoryRepository categoryRepository;
    private final ShippingMethodRepository shippingMethodRepository;
    private final CouponRepository couponRepository;
    private final BannerRepository bannerRepository;
    private final BrandRepository brandRepository;
    private final AttributeTypeRepository attributeTypeRepository;
    private final AttributeValueRepository attributeValueRepository;
    private final ProductVariantRepository productVariantRepository;
    private final ProductAttributeTypeRepository productAttributeTypeRepository;
    private final VariantAttributeValueRepository variantAttributeValueRepository;
    private final PasswordEncoder passwordEncoder;
    private final com.miniecommerce.ecommerce.service.ProductService productService;
    private final JsonDataSeeder jsonDataSeeder;

    // Store attribute values for easy lookup
    private Map<String, AttributeValue> colorMap = new HashMap<>();
    private Map<String, AttributeValue> storageMap = new HashMap<>();
    private Map<String, AttributeValue> sizeMap = new HashMap<>();

    @Override
    public void run(String... args) {
        initializeUsers();

        // Use JSON seeder for brands, categories, attributes, and products
        jsonDataSeeder.seedFromJson();

        initializeShippingMethods();
        initializeCoupons();
        initializeBanners();

        // Migrate any existing products that don't have variants (Shopify-style requirement)
        int migratedCount = productService.migrateProductsWithoutVariants();
        if (migratedCount > 0) {
            log.info("Migrated {} products to have default variants", migratedCount);
        }
    }

    private void initializeBrands() {
        if (brandRepository.count() == 0) {
            List<Brand> brands = List.of(
                    Brand.builder()
                            .name("Apple")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/f/fa/Apple_logo_black.svg/100px-Apple_logo_black.svg.png")
                            .build(),
                    Brand.builder()
                            .name("Samsung")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/2/24/Samsung_Logo.svg/100px-Samsung_Logo.svg.png")
                            .build(),
                    Brand.builder()
                            .name("Sony")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/c/ca/Sony_logo.svg/100px-Sony_logo.svg.png")
                            .build(),
                    Brand.builder()
                            .name("Bose")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/8/8c/Bose_logo.svg/100px-Bose_logo.svg.png")
                            .build(),
                    Brand.builder()
                            .name("JBL")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/1/1a/JBL_logo.svg/100px-JBL_logo.svg.png")
                            .build(),
                    Brand.builder()
                            .name("Logitech")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/a/a0/Logitech_logo.svg/100px-Logitech_logo.svg.png")
                            .build(),
                    Brand.builder()
                            .name("Anker")
                            .logoUrl("https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=100&h=100&fit=crop")
                            .build(),
                    Brand.builder()
                            .name("Dell")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/4/48/Dell_Logo.svg/100px-Dell_Logo.svg.png")
                            .build(),
                    Brand.builder()
                            .name("Google")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/2/2f/Google_2015_logo.svg/100px-Google_2015_logo.svg.png")
                            .build(),
                    Brand.builder()
                            .name("Microsoft")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/9/96/Microsoft_logo_%282012%29.svg/100px-Microsoft_logo_%282012%29.svg.png")
                            .build(),
                    Brand.builder()
                            .name("Xiaomi")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/a/ae/Xiaomi_logo_%282021-%29.svg/100px-Xiaomi_logo_%282021-%29.svg.png")
                            .build(),
                    Brand.builder()
                            .name("OnePlus")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/9/9e/OnePlus_logo.svg/100px-OnePlus_logo.svg.png")
                            .build(),
                    Brand.builder()
                            .name("Sennheiser")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/f/fb/Sennheiser_logo.svg/100px-Sennheiser_logo.svg.png")
                            .build(),
                    Brand.builder()
                            .name("Bang & Olufsen")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/1/10/Bang_olufsen_logo.svg/100px-Bang_olufsen_logo.svg.png")
                            .build(),
                    Brand.builder()
                            .name("Marshall")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/f/f2/Marshall_Amplification_logo.svg/100px-Marshall_Amplification_logo.svg.png")
                            .build(),
                    Brand.builder()
                            .name("Razer")
                            .logoUrl("https://upload.wikimedia.org/wikipedia/commons/thumb/6/64/Razer_2017_logo.svg/100px-Razer_2017_logo.svg.png")
                            .build()
            );
            brandRepository.saveAll(brands);
            log.info("Brands created: {} brands", brands.size());
        }
    }

    private void initializeAttributes() {
        if (attributeTypeRepository.count() == 0) {
            // Color attribute type
            AttributeType color = AttributeType.builder()
                    .name("color")
                    .displayName("Color")
                    .sortOrder(1)
                    .build();
            attributeTypeRepository.save(color);

            // Core colors - minimal and realistic
            List<AttributeValue> colorValues = List.of(
                    AttributeValue.builder().attributeType(color).value("black").displayValue("Black").colorCode("#000000").sortOrder(1).build(),
                    AttributeValue.builder().attributeType(color).value("white").displayValue("White").colorCode("#FFFFFF").sortOrder(2).build(),
                    AttributeValue.builder().attributeType(color).value("silver").displayValue("Silver").colorCode("#C0C0C0").sortOrder(3).build(),
                    AttributeValue.builder().attributeType(color).value("space-gray").displayValue("Space Gray").colorCode("#4A4A4A").sortOrder(4).build(),
                    AttributeValue.builder().attributeType(color).value("blue").displayValue("Blue").colorCode("#007AFF").sortOrder(5).build(),
                    AttributeValue.builder().attributeType(color).value("red").displayValue("Red").colorCode("#FF3B30").sortOrder(6).build(),
                    AttributeValue.builder().attributeType(color).value("gold").displayValue("Gold").colorCode("#FFD700").sortOrder(7).build(),
                    AttributeValue.builder().attributeType(color).value("pink").displayValue("Pink").colorCode("#FF69B4").sortOrder(8).build(),
                    AttributeValue.builder().attributeType(color).value("green").displayValue("Green").colorCode("#34C759").sortOrder(9).build(),
                    AttributeValue.builder().attributeType(color).value("purple").displayValue("Purple").colorCode("#8B5CF6").sortOrder(10).build()
            );
            attributeValueRepository.saveAll(colorValues);
            colorValues.forEach(v -> colorMap.put(v.getValue(), v));

            // Storage attribute type
            AttributeType storage = AttributeType.builder()
                    .name("storage")
                    .displayName("Storage")
                    .sortOrder(2)
                    .build();
            attributeTypeRepository.save(storage);

            List<AttributeValue> storageValues = List.of(
                    AttributeValue.builder().attributeType(storage).value("128gb").displayValue("128 GB").sortOrder(1).build(),
                    AttributeValue.builder().attributeType(storage).value("256gb").displayValue("256 GB").sortOrder(2).build(),
                    AttributeValue.builder().attributeType(storage).value("512gb").displayValue("512 GB").sortOrder(3).build(),
                    AttributeValue.builder().attributeType(storage).value("1tb").displayValue("1 TB").sortOrder(4).build(),
                    AttributeValue.builder().attributeType(storage).value("2tb").displayValue("2 TB").sortOrder(5).build()
            );
            attributeValueRepository.saveAll(storageValues);
            storageValues.forEach(v -> storageMap.put(v.getValue(), v));

            // Size attribute type (for watch bands, cases, etc.)
            AttributeType size = AttributeType.builder()
                    .name("size")
                    .displayName("Size")
                    .sortOrder(3)
                    .build();
            attributeTypeRepository.save(size);

            List<AttributeValue> sizeValues = List.of(
                    AttributeValue.builder().attributeType(size).value("41mm").displayValue("41mm").sortOrder(1).build(),
                    AttributeValue.builder().attributeType(size).value("45mm").displayValue("45mm").sortOrder(2).build(),
                    AttributeValue.builder().attributeType(size).value("11-inch").displayValue("11 inch").sortOrder(3).build(),
                    AttributeValue.builder().attributeType(size).value("13-inch").displayValue("13 inch").sortOrder(4).build(),
                    AttributeValue.builder().attributeType(size).value("15-inch").displayValue("15 inch").sortOrder(5).build()
            );
            attributeValueRepository.saveAll(sizeValues);
            sizeValues.forEach(v -> sizeMap.put(v.getValue(), v));

            log.info("Attributes created: 3 types with {} total values",
                    colorValues.size() + storageValues.size() + sizeValues.size());
        } else {
            // Load existing values into maps
            attributeValueRepository.findByAttributeTypeName("color").forEach(v -> colorMap.put(v.getValue(), v));
            attributeValueRepository.findByAttributeTypeName("storage").forEach(v -> storageMap.put(v.getValue(), v));
            attributeValueRepository.findByAttributeTypeName("size").forEach(v -> sizeMap.put(v.getValue(), v));
        }
    }

    private void initializeUsers() {
        if (!userRepository.existsByEmail("admin@gmail.com")) {
            User admin = User.builder()
                    .email("admin@gmail.com")
                    .password(passwordEncoder.encode("admin123"))
                    .role(Role.ADMIN)
                    .build();
            userRepository.save(admin);
            log.info("Admin user created: admin@gmail.com / admin123");
        }

        if (!userRepository.existsByEmail("test@gmail.com")) {
            User testUser = User.builder()
                    .email("test@gmail.com")
                    .password(passwordEncoder.encode("test123"))
                    .role(Role.USER)
                    .build();
            userRepository.save(testUser);
            log.info("Test user created: test@gmail.com / test123");
        }
    }

    private void initializeCategories() {
        if (categoryRepository.count() == 0) {
            // Root categories
            Category electronics = Category.builder()
                    .name("Electronics")
                    .description("Electronic devices and gadgets")
                    .imageUrl("https://images.unsplash.com/photo-1498049794561-7780e7231661?w=400&h=400&fit=crop")
                    .sortOrder(1)
                    .build();
            categoryRepository.save(electronics);

            // Electronics subcategories
            Category smartphones = Category.builder()
                    .name("Smartphones")
                    .description("Latest smartphones from top brands")
                    .imageUrl("https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=400&h=400&fit=crop")
                    .parent(electronics)
                    .sortOrder(1)
                    .build();
            categoryRepository.save(smartphones);

            Category tablets = Category.builder()
                    .name("Tablets")
                    .description("Tablets and e-readers")
                    .imageUrl("https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=400&h=400&fit=crop")
                    .parent(electronics)
                    .sortOrder(2)
                    .build();
            categoryRepository.save(tablets);

            Category laptops = Category.builder()
                    .name("Laptops")
                    .description("Laptops and notebooks")
                    .imageUrl("https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=400&h=400&fit=crop")
                    .parent(electronics)
                    .sortOrder(3)
                    .build();
            categoryRepository.save(laptops);

            Category smartwatches = Category.builder()
                    .name("Smartwatches")
                    .description("Smartwatches and fitness trackers")
                    .imageUrl("https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=400&h=400&fit=crop")
                    .parent(electronics)
                    .sortOrder(4)
                    .build();
            categoryRepository.save(smartwatches);

            // Audio category
            Category audio = Category.builder()
                    .name("Audio")
                    .description("Headphones, earbuds, and speakers")
                    .imageUrl("https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400&h=400&fit=crop")
                    .sortOrder(2)
                    .build();
            categoryRepository.save(audio);

            Category headphones = Category.builder()
                    .name("Headphones")
                    .description("Over-ear and on-ear headphones")
                    .imageUrl("https://images.unsplash.com/photo-1618366712010-f4ae9c647dcb?w=400&h=400&fit=crop")
                    .parent(audio)
                    .sortOrder(1)
                    .build();
            categoryRepository.save(headphones);

            Category earbuds = Category.builder()
                    .name("Earbuds")
                    .description("True wireless and wired earbuds")
                    .imageUrl("https://images.unsplash.com/photo-1606220588913-b3aacb4d2f46?w=400&h=400&fit=crop")
                    .parent(audio)
                    .sortOrder(2)
                    .build();
            categoryRepository.save(earbuds);

            Category speakers = Category.builder()
                    .name("Speakers")
                    .description("Bluetooth and smart speakers")
                    .imageUrl("https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=400&h=400&fit=crop")
                    .parent(audio)
                    .sortOrder(3)
                    .build();
            categoryRepository.save(speakers);

            // Accessories category
            Category accessories = Category.builder()
                    .name("Accessories")
                    .description("Tech accessories and gadgets")
                    .imageUrl("https://images.unsplash.com/photo-1625895197185-efcec01cffe0?w=400&h=400&fit=crop")
                    .sortOrder(3)
                    .build();
            categoryRepository.save(accessories);

            Category chargers = Category.builder()
                    .name("Chargers & Cables")
                    .description("Power adapters, cables, and power banks")
                    .imageUrl("https://images.unsplash.com/photo-1583394838336-acd977736f90?w=400&h=400&fit=crop")
                    .parent(accessories)
                    .sortOrder(1)
                    .build();
            categoryRepository.save(chargers);

            Category cases = Category.builder()
                    .name("Cases & Protection")
                    .description("Protective cases and screen protectors")
                    .imageUrl("https://images.unsplash.com/photo-1601784551446-20c9e07cdbdb?w=400&h=400&fit=crop")
                    .parent(accessories)
                    .sortOrder(2)
                    .build();
            categoryRepository.save(cases);

            Category keyboards = Category.builder()
                    .name("Keyboards & Mice")
                    .description("Wireless keyboards and mice")
                    .imageUrl("https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=400&h=400&fit=crop")
                    .parent(accessories)
                    .sortOrder(3)
                    .build();
            categoryRepository.save(keyboards);

            // Gaming category
            Category gaming = Category.builder()
                    .name("Gaming")
                    .description("Gaming gear and accessories")
                    .imageUrl("https://images.unsplash.com/photo-1612287230202-1ff1d85d1bdf?w=400&h=400&fit=crop")
                    .sortOrder(4)
                    .build();
            categoryRepository.save(gaming);

            // Home & Kitchen category
            Category homeKitchen = Category.builder()
                    .name("Home & Kitchen")
                    .description("Home appliances and kitchen essentials")
                    .imageUrl("https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=400&h=400&fit=crop")
                    .sortOrder(5)
                    .build();
            categoryRepository.save(homeKitchen);

            Category appliances = Category.builder()
                    .name("Appliances")
                    .description("Home appliances")
                    .imageUrl("https://images.unsplash.com/photo-1585771724684-38269d6639fd?w=400&h=400&fit=crop")
                    .parent(homeKitchen)
                    .sortOrder(1)
                    .build();
            categoryRepository.save(appliances);

            Category kitchenware = Category.builder()
                    .name("Kitchenware")
                    .description("Kitchen tools and utensils")
                    .imageUrl("https://images.unsplash.com/photo-1556909114-44e3e70034e2?w=400&h=400&fit=crop")
                    .parent(homeKitchen)
                    .sortOrder(2)
                    .build();
            categoryRepository.save(kitchenware);

            // Fashion category
            Category fashion = Category.builder()
                    .name("Fashion")
                    .description("Clothing and fashion accessories")
                    .imageUrl("https://images.unsplash.com/photo-1445205170230-053b83016050?w=400&h=400&fit=crop")
                    .sortOrder(6)
                    .build();
            categoryRepository.save(fashion);

            Category mensClothing = Category.builder()
                    .name("Men's Clothing")
                    .description("Men's fashion and apparel")
                    .imageUrl("https://images.unsplash.com/photo-1617137968427-85924c800a22?w=400&h=400&fit=crop")
                    .parent(fashion)
                    .sortOrder(1)
                    .build();
            categoryRepository.save(mensClothing);

            Category womensClothing = Category.builder()
                    .name("Women's Clothing")
                    .description("Women's fashion and apparel")
                    .imageUrl("https://images.unsplash.com/photo-1567401893414-76b7b1e5a7a5?w=400&h=400&fit=crop")
                    .parent(fashion)
                    .sortOrder(2)
                    .build();
            categoryRepository.save(womensClothing);

            Category shoes = Category.builder()
                    .name("Shoes")
                    .description("Footwear for all occasions")
                    .imageUrl("https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400&h=400&fit=crop")
                    .parent(fashion)
                    .sortOrder(3)
                    .build();
            categoryRepository.save(shoes);

            // Beauty & Personal Care
            Category beauty = Category.builder()
                    .name("Beauty & Personal Care")
                    .description("Skincare, makeup, and personal care")
                    .imageUrl("https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=400&h=400&fit=crop")
                    .sortOrder(7)
                    .build();
            categoryRepository.save(beauty);

            Category skincare = Category.builder()
                    .name("Skincare")
                    .description("Face and body skincare products")
                    .imageUrl("https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=400&h=400&fit=crop")
                    .parent(beauty)
                    .sortOrder(1)
                    .build();
            categoryRepository.save(skincare);

            Category makeup = Category.builder()
                    .name("Makeup")
                    .description("Cosmetics and makeup products")
                    .imageUrl("https://images.unsplash.com/photo-1512496015851-a90fb38ba796?w=400&h=400&fit=crop")
                    .parent(beauty)
                    .sortOrder(2)
                    .build();
            categoryRepository.save(makeup);

            // Sports & Outdoors
            Category sports = Category.builder()
                    .name("Sports & Outdoors")
                    .description("Sports equipment and outdoor gear")
                    .imageUrl("https://images.unsplash.com/photo-1517649763962-0c623066013b?w=400&h=400&fit=crop")
                    .sortOrder(8)
                    .build();
            categoryRepository.save(sports);

            Category fitness = Category.builder()
                    .name("Fitness Equipment")
                    .description("Gym and workout equipment")
                    .imageUrl("https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&h=400&fit=crop")
                    .parent(sports)
                    .sortOrder(1)
                    .build();
            categoryRepository.save(fitness);

            Category outdoor = Category.builder()
                    .name("Outdoor Recreation")
                    .description("Camping, hiking, and outdoor activities")
                    .imageUrl("https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=400&h=400&fit=crop")
                    .parent(sports)
                    .sortOrder(2)
                    .build();
            categoryRepository.save(outdoor);

            // Books & Media
            Category books = Category.builder()
                    .name("Books & Media")
                    .description("Books, movies, and music")
                    .imageUrl("https://images.unsplash.com/photo-1495446815901-a7297e633e8d?w=400&h=400&fit=crop")
                    .sortOrder(9)
                    .build();
            categoryRepository.save(books);

            // Toys & Games
            Category toys = Category.builder()
                    .name("Toys & Games")
                    .description("Toys, games, and entertainment")
                    .imageUrl("https://images.unsplash.com/photo-1558060370-d644479cb6f7?w=400&h=400&fit=crop")
                    .sortOrder(10)
                    .build();
            categoryRepository.save(toys);

            // Health & Wellness
            Category health = Category.builder()
                    .name("Health & Wellness")
                    .description("Health products and supplements")
                    .imageUrl("https://images.unsplash.com/photo-1505576399279-565b52d4ac71?w=400&h=400&fit=crop")
                    .sortOrder(11)
                    .build();
            categoryRepository.save(health);

            // Office & School
            Category office = Category.builder()
                    .name("Office & School")
                    .description("Office supplies and school essentials")
                    .imageUrl("https://images.unsplash.com/photo-1497366216548-37526070297c?w=400&h=400&fit=crop")
                    .sortOrder(12)
                    .build();
            categoryRepository.save(office);

            // Pet Supplies
            Category pets = Category.builder()
                    .name("Pet Supplies")
                    .description("Food, toys, and accessories for pets")
                    .imageUrl("https://images.unsplash.com/photo-1587300003388-59208cc962cb?w=400&h=400&fit=crop")
                    .sortOrder(13)
                    .build();
            categoryRepository.save(pets);

            // Automotive
            Category automotive = Category.builder()
                    .name("Automotive")
                    .description("Car accessories and parts")
                    .imageUrl("https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?w=400&h=400&fit=crop")
                    .sortOrder(14)
                    .build();
            categoryRepository.save(automotive);

            log.info("Categories created");
        }
    }

    private void initializeProductsWithVariants() {
        if (productRepository.count() == 0) {
            // Fetch categories
            Category smartphones = categoryRepository.findByNameIgnoreCase("Smartphones").orElse(null);
            Category tablets = categoryRepository.findByNameIgnoreCase("Tablets").orElse(null);
            Category laptops = categoryRepository.findByNameIgnoreCase("Laptops").orElse(null);
            Category smartwatches = categoryRepository.findByNameIgnoreCase("Smartwatches").orElse(null);
            Category headphones = categoryRepository.findByNameIgnoreCase("Headphones").orElse(null);
            Category earbuds = categoryRepository.findByNameIgnoreCase("Earbuds").orElse(null);
            Category speakers = categoryRepository.findByNameIgnoreCase("Speakers").orElse(null);
            Category chargers = categoryRepository.findByNameIgnoreCase("Chargers & Cables").orElse(null);
            Category keyboards = categoryRepository.findByNameIgnoreCase("Keyboards & Mice").orElse(null);

            // Fetch brands
            Brand apple = brandRepository.findByNameIgnoreCase("Apple").orElse(null);
            Brand samsung = brandRepository.findByNameIgnoreCase("Samsung").orElse(null);
            Brand sony = brandRepository.findByNameIgnoreCase("Sony").orElse(null);
            Brand bose = brandRepository.findByNameIgnoreCase("Bose").orElse(null);
            Brand jbl = brandRepository.findByNameIgnoreCase("JBL").orElse(null);
            Brand logitech = brandRepository.findByNameIgnoreCase("Logitech").orElse(null);
            Brand anker = brandRepository.findByNameIgnoreCase("Anker").orElse(null);
            Brand google = brandRepository.findByNameIgnoreCase("Google").orElse(null);
            Brand marshall = brandRepository.findByNameIgnoreCase("Marshall").orElse(null);
            Brand sennheiser = brandRepository.findByNameIgnoreCase("Sennheiser").orElse(null);

            // Fetch attribute types
            AttributeType colorType = attributeTypeRepository.findByNameIgnoreCase("color").orElse(null);
            AttributeType storageType = attributeTypeRepository.findByNameIgnoreCase("storage").orElse(null);
            AttributeType sizeType = attributeTypeRepository.findByNameIgnoreCase("size").orElse(null);

            // Define dates
            LocalDateTime now = LocalDateTime.now();
            LocalDateTime twoDaysAgo = now.minusDays(2);
            LocalDateTime threeDaysAgo = now.minusDays(3);
            LocalDateTime fiveDaysAgo = now.minusDays(5);
            LocalDateTime oneWeekAgo = now.minusDays(7);
            LocalDateTime twoWeeksAgo = now.minusDays(14);
            LocalDateTime oneMonthAgo = now.minusDays(30);
            LocalDateTime twoMonthsAgo = now.minusDays(60);

            int variantCount = 0;

            // ==================== SMARTPHONES ====================

            // iPhone 15 Pro Max with Color + Storage variants
            Product iphone15ProMax = Product.builder()
                    .name("iPhone 15 Pro Max")
                    .description("6.7-inch Super Retina XDR display with ProMotion (120Hz). A17 Pro chip with 6-core GPU. Pro camera system: 48MP Main, 12MP Ultra Wide, 12MP 5x Telephoto. Titanium design, Action button, USB-C with USB 3 speeds.")
                    .price(1199.00)
                    .stock(0) // Stock managed at variant level
                    .sku("APL-IP15PM")
                    .imageUrl("https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=400&h=400&fit=crop")
                    .category(smartphones)
                    .brand(apple)
                    .isFeatured(true)
                    .createdAt(twoDaysAgo)
                    .build();
            productRepository.save(iphone15ProMax);

            // Add attribute types to product
            addAttributeTypesToProduct(iphone15ProMax, colorType, storageType);

            // Create variants for iPhone 15 Pro Max
            String[][] iphone15Variants = {
                    {"space-gray", "256gb", "1199.00", "15"},
                    {"space-gray", "512gb", "1399.00", "12"},
                    {"space-gray", "1tb", "1599.00", "8"},
                    {"blue", "256gb", "1199.00", "18"},
                    {"blue", "512gb", "1399.00", "10"},
                    {"blue", "1tb", "1599.00", "5"},
                    {"white", "256gb", "1199.00", "14"},
                    {"white", "512gb", "1399.00", "9"},
                    {"black", "256gb", "1199.00", "20"},
                    {"black", "512gb", "1399.00", "11"},
                    {"black", "1tb", "1599.00", "6"}
            };
            variantCount += createProductVariants(iphone15ProMax, iphone15Variants, "color", "storage");

            // Samsung Galaxy S24 Ultra with Color + Storage variants
            Product galaxyS24Ultra = Product.builder()
                    .name("Samsung Galaxy S24 Ultra")
                    .description("6.8-inch QHD+ Dynamic AMOLED 2X display (120Hz). Snapdragon 8 Gen 3 processor. 200MP main camera with AI features. Built-in S Pen. Titanium frame with Gorilla Armor glass.")
                    .price(1299.99)
                    .stock(0)
                    .sku("SAM-S24U")
                    .imageUrl("https://images.unsplash.com/photo-1610945415295-d9bbf067e59c?w=400&h=400&fit=crop")
                    .category(smartphones)
                    .brand(samsung)
                    .isFeatured(true)
                    .createdAt(threeDaysAgo)
                    .build();
            productRepository.save(galaxyS24Ultra);
            addAttributeTypesToProduct(galaxyS24Ultra, colorType, storageType);

            String[][] s24Variants = {
                    {"space-gray", "256gb", "1299.99", "16"},
                    {"space-gray", "512gb", "1419.99", "12"},
                    {"space-gray", "1tb", "1659.99", "6"},
                    {"purple", "256gb", "1299.99", "14"},
                    {"purple", "512gb", "1419.99", "10"},
                    {"gold", "256gb", "1299.99", "11"},
                    {"gold", "512gb", "1419.99", "8"},
                    {"black", "256gb", "1299.99", "18"},
                    {"black", "512gb", "1419.99", "13"}
            };
            variantCount += createProductVariants(galaxyS24Ultra, s24Variants, "color", "storage");

            // Google Pixel 8 Pro
            Product pixel8Pro = Product.builder()
                    .name("Google Pixel 8 Pro")
                    .description("6.7-inch LTPO OLED display (120Hz). Google Tensor G3 chip. 50MP main camera with Magic Eraser and Photo Unblur. 7 years of OS and security updates. IP68 water resistance.")
                    .price(999.00)
                    .stock(0)
                    .sku("GOO-PX8P")
                    .imageUrl("https://images.unsplash.com/photo-1598327105666-5b89351aff97?w=400&h=400&fit=crop")
                    .category(smartphones)
                    .brand(google)
                    .isFeatured(false)
                    .createdAt(oneWeekAgo)
                    .build();
            productRepository.save(pixel8Pro);
            addAttributeTypesToProduct(pixel8Pro, colorType, storageType);

            String[][] pixel8Variants = {
                    {"black", "128gb", "999.00", "12"},
                    {"black", "256gb", "1059.00", "10"},
                    {"white", "128gb", "999.00", "14"},
                    {"white", "256gb", "1059.00", "8"},
                    {"blue", "128gb", "999.00", "9"},
                    {"blue", "256gb", "1059.00", "7"}
            };
            variantCount += createProductVariants(pixel8Pro, pixel8Variants, "color", "storage");

            // ==================== TABLETS ====================

            // iPad Pro M4
            Product ipadProM4 = Product.builder()
                    .name("iPad Pro M4")
                    .description("Ultra Retina XDR OLED display (1000 nits SDR, 1600 nits HDR). Apple M4 chip with 10-core CPU. ProMotion 120Hz. Face ID. Thunderbolt/USB 4. Apple Pencil Pro support.")
                    .price(1299.00)
                    .stock(0)
                    .sku("APL-IPP-M4")
                    .imageUrl("https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=400&h=400&fit=crop")
                    .category(tablets)
                    .brand(apple)
                    .isFeatured(true)
                    .createdAt(fiveDaysAgo)
                    .build();
            productRepository.save(ipadProM4);
            addAttributeTypesToProduct(ipadProM4, colorType, storageType);

            String[][] ipadProVariants = {
                    {"silver", "256gb", "1299.00", "8"},
                    {"silver", "512gb", "1499.00", "6"},
                    {"silver", "1tb", "1799.00", "4"},
                    {"space-gray", "256gb", "1299.00", "10"},
                    {"space-gray", "512gb", "1499.00", "7"},
                    {"space-gray", "1tb", "1799.00", "5"},
                    {"space-gray", "2tb", "2199.00", "3"}
            };
            variantCount += createProductVariants(ipadProM4, ipadProVariants, "color", "storage");

            // Samsung Galaxy Tab S9 Ultra
            Product galaxyTabS9 = Product.builder()
                    .name("Samsung Galaxy Tab S9 Ultra")
                    .description("14.6-inch Dynamic AMOLED 2X display (120Hz). Snapdragon 8 Gen 2. S Pen included. IP68 water resistance. 11,200mAh battery.")
                    .price(1199.99)
                    .compareAtPrice(1299.99)
                    .stock(0)
                    .sku("SAM-TABS9U")
                    .imageUrl("https://images.unsplash.com/photo-1561154464-82e9adf32764?w=400&h=400&fit=crop")
                    .category(tablets)
                    .brand(samsung)
                    .createdAt(twoWeeksAgo)
                    .build();
            productRepository.save(galaxyTabS9);
            addAttributeTypesToProduct(galaxyTabS9, colorType, storageType);

            String[][] tabS9Variants = {
                    {"black", "256gb", "1199.99", "7"},
                    {"black", "512gb", "1319.99", "5"},
                    {"white", "256gb", "1199.99", "6"},
                    {"white", "512gb", "1319.99", "4"}
            };
            variantCount += createProductVariants(galaxyTabS9, tabS9Variants, "color", "storage");

            // ==================== LAPTOPS ====================

            // MacBook Air M3
            Product macbookAirM3 = Product.builder()
                    .name("MacBook Air M3")
                    .description("13.6-inch Liquid Retina display. Apple M3 chip with 8-core CPU and 8-core GPU. 18 hours battery life. 1080p FaceTime HD camera. MagSafe charging. Weighs just 2.7 lbs.")
                    .price(1099.00)
                    .stock(0)
                    .sku("APL-MBA-M3")
                    .imageUrl("https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400&h=400&fit=crop")
                    .category(laptops)
                    .brand(apple)
                    .isFeatured(true)
                    .createdAt(threeDaysAgo)
                    .build();
            productRepository.save(macbookAirM3);
            addAttributeTypesToProduct(macbookAirM3, colorType, storageType);

            String[][] macbookVariants = {
                    {"black", "256gb", "1099.00", "10"},
                    {"black", "512gb", "1299.00", "7"},
                    {"gold", "256gb", "1099.00", "12"},
                    {"gold", "512gb", "1299.00", "8"},
                    {"space-gray", "256gb", "1099.00", "14"},
                    {"space-gray", "512gb", "1299.00", "9"},
                    {"silver", "256gb", "1099.00", "11"},
                    {"silver", "512gb", "1299.00", "6"}
            };
            variantCount += createProductVariants(macbookAirM3, macbookVariants, "color", "storage");

            // ==================== HEADPHONES ====================

            // Sony WH-1000XM5
            Product sonyWH1000XM5 = Product.builder()
                    .name("Sony WH-1000XM5")
                    .description("Industry-leading noise cancellation with Auto NC Optimizer. 30-hour battery life. Crystal clear hands-free calling with 4 beamforming mics. 30mm drivers. Multipoint connection.")
                    .price(399.99)
                    .compareAtPrice(449.99)
                    .stock(0)
                    .sku("SNY-WH1000XM5")
                    .imageUrl("https://images.unsplash.com/photo-1618366712010-f4ae9c647dcb?w=400&h=400&fit=crop")
                    .category(headphones)
                    .brand(sony)
                    .isFeatured(true)
                    .createdAt(fiveDaysAgo)
                    .build();
            productRepository.save(sonyWH1000XM5);
            addAttributeTypesToProduct(sonyWH1000XM5, colorType, null);

            String[][] sonyHeadphoneVariants = {
                    {"black", null, "399.99", "20"},
                    {"silver", null, "399.99", "15"},
                    {"blue", null, "399.99", "12"},
                    {"pink", null, "399.99", "8"}
            };
            variantCount += createProductVariants(sonyWH1000XM5, sonyHeadphoneVariants, "color", null);

            // Bose QuietComfort Ultra Headphones
            Product boseQCUltra = Product.builder()
                    .name("Bose QuietComfort Ultra Headphones")
                    .description("World-class noise cancellation with CustomTune technology. Immersive Audio with head tracking. Up to 24 hours battery life. Luxurious protein leather cushions.")
                    .price(429.00)
                    .stock(0)
                    .sku("BSE-QCUH")
                    .imageUrl("https://images.unsplash.com/photo-1546435770-a3e426bf472b?w=400&h=400&fit=crop")
                    .category(headphones)
                    .brand(bose)
                    .createdAt(twoDaysAgo)
                    .build();
            productRepository.save(boseQCUltra);
            addAttributeTypesToProduct(boseQCUltra, colorType, null);

            String[][] boseVariants = {
                    {"black", null, "429.00", "14"},
                    {"white", null, "429.00", "11"}
            };
            variantCount += createProductVariants(boseQCUltra, boseVariants, "color", null);

            // Sennheiser Momentum 4 Wireless
            Product sennheiserMomentum4 = Product.builder()
                    .name("Sennheiser Momentum 4 Wireless")
                    .description("Audiophile-grade 42mm drivers. Adaptive noise cancellation. 60 hours battery life. Premium materials with leather headband. aptX Adaptive support.")
                    .price(349.95)
                    .stock(0)
                    .sku("SEN-MOM4")
                    .imageUrl("https://images.unsplash.com/photo-1484704849700-f032a568e944?w=400&h=400&fit=crop")
                    .category(headphones)
                    .brand(sennheiser)
                    .createdAt(oneMonthAgo)
                    .build();
            productRepository.save(sennheiserMomentum4);
            addAttributeTypesToProduct(sennheiserMomentum4, colorType, null);

            String[][] sennheiserVariants = {
                    {"black", null, "349.95", "10"},
                    {"white", null, "349.95", "8"}
            };
            variantCount += createProductVariants(sennheiserMomentum4, sennheiserVariants, "color", null);

            // ==================== EARBUDS ====================

            // AirPods Pro 2
            Product airpodsPro2 = Product.builder()
                    .name("AirPods Pro 2")
                    .description("Active Noise Cancellation up to 2x more effective. Adaptive Transparency mode. Personalized Spatial Audio with dynamic head tracking. H2 chip. MagSafe charging case. IP54 rated.")
                    .price(249.00)
                    .stock(65)
                    .sku("APL-APP2")
                    .imageUrl("https://images.unsplash.com/photo-1606220588913-b3aacb4d2f46?w=400&h=400&fit=crop")
                    .category(earbuds)
                    .brand(apple)
                    .isFeatured(true)
                    .createdAt(fiveDaysAgo)
                    .build();
            productRepository.save(airpodsPro2);
            // No variants for AirPods Pro (single color)

            // Samsung Galaxy Buds3 Pro
            Product galaxyBuds3Pro = Product.builder()
                    .name("Samsung Galaxy Buds3 Pro")
                    .description("Intelligent ANC with Adaptive Noise Control. 360 Audio with head tracking. Hi-Fi sound with 2-way speakers. IP57 water resistance. Up to 30 hours total battery.")
                    .price(249.99)
                    .stock(0)
                    .sku("SAM-GB3P")
                    .imageUrl("https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=400&h=400&fit=crop")
                    .category(earbuds)
                    .brand(samsung)
                    .createdAt(oneWeekAgo)
                    .build();
            productRepository.save(galaxyBuds3Pro);
            addAttributeTypesToProduct(galaxyBuds3Pro, colorType, null);

            String[][] buds3Variants = {
                    {"silver", null, "249.99", "18"},
                    {"white", null, "249.99", "15"}
            };
            variantCount += createProductVariants(galaxyBuds3Pro, buds3Variants, "color", null);

            // ==================== SPEAKERS ====================

            // JBL Charge 5
            Product jblCharge5 = Product.builder()
                    .name("JBL Charge 5")
                    .description("Bold JBL Original Pro Sound with optimized long excursion driver. IP67 waterproof and dustproof. 20 hours of playtime. Built-in powerbank. PartyBoost compatible.")
                    .price(179.95)
                    .compareAtPrice(199.95)
                    .stock(0)
                    .sku("JBL-CHG5")
                    .imageUrl("https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=400&h=400&fit=crop")
                    .category(speakers)
                    .brand(jbl)
                    .createdAt(oneMonthAgo)
                    .build();
            productRepository.save(jblCharge5);
            addAttributeTypesToProduct(jblCharge5, colorType, null);

            String[][] jblVariants = {
                    {"black", null, "179.95", "22"},
                    {"blue", null, "179.95", "15"},
                    {"red", null, "179.95", "12"},
                    {"white", null, "179.95", "14"},
                    {"green", null, "179.95", "8"}
            };
            variantCount += createProductVariants(jblCharge5, jblVariants, "color", null);

            // Marshall Stanmore III
            Product marshallStanmore = Product.builder()
                    .name("Marshall Stanmore III")
                    .description("Iconic Marshall design with powerful stereo sound. Dynamic Loudness adjusts bass and treble at any volume. Bluetooth 5.2 with aptX HD. HDMI connectivity. Multi-host functionality.")
                    .price(379.99)
                    .stock(0)
                    .sku("MAR-STN3")
                    .imageUrl("https://images.unsplash.com/photo-1545454675-3531b543be5d?w=400&h=400&fit=crop")
                    .category(speakers)
                    .brand(marshall)
                    .isFeatured(false)
                    .createdAt(twoWeeksAgo)
                    .build();
            productRepository.save(marshallStanmore);
            addAttributeTypesToProduct(marshallStanmore, colorType, null);

            String[][] marshallVariants = {
                    {"black", null, "379.99", "9"},
                    {"white", null, "379.99", "7"}
            };
            variantCount += createProductVariants(marshallStanmore, marshallVariants, "color", null);

            // Bose SoundLink Flex
            Product boseSoundlinkFlex = Product.builder()
                    .name("Bose SoundLink Flex")
                    .description("PositionIQ technology optimizes sound based on orientation. IP67 waterproof, floats in water. 12 hours battery life. Built-in microphone for calls. USB-C charging.")
                    .price(149.00)
                    .stock(0)
                    .sku("BSE-SLF")
                    .imageUrl("https://images.unsplash.com/photo-1589003077984-894e133dabab?w=400&h=400&fit=crop")
                    .category(speakers)
                    .brand(bose)
                    .createdAt(twoMonthsAgo)
                    .build();
            productRepository.save(boseSoundlinkFlex);
            addAttributeTypesToProduct(boseSoundlinkFlex, colorType, null);

            String[][] boseFlexVariants = {
                    {"black", null, "149.00", "16"},
                    {"white", null, "149.00", "12"},
                    {"blue", null, "149.00", "9"},
                    {"green", null, "149.00", "7"}
            };
            variantCount += createProductVariants(boseSoundlinkFlex, boseFlexVariants, "color", null);

            // ==================== CHARGERS & ACCESSORIES ====================

            // Anker 737 Power Bank
            Product anker737 = Product.builder()
                    .name("Anker 737 Power Bank")
                    .description("24,000mAh capacity with 140W max output. Charges MacBook Pro to 50% in 40 minutes. Smart digital display shows battery status. USB-C and USB-A ports.")
                    .price(149.99)
                    .compareAtPrice(179.99)
                    .stock(45)
                    .sku("ANK-737")
                    .imageUrl("https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=400&h=400&fit=crop")
                    .category(chargers)
                    .brand(anker)
                    .createdAt(fiveDaysAgo)
                    .build();
            productRepository.save(anker737);

            // Apple MagSafe Charger
            Product magSafe = Product.builder()
                    .name("Apple MagSafe Charger")
                    .description("Perfectly aligned magnets attach to iPhone 12 or later for faster wireless charging up to 15W. Works with Qi-certified devices.")
                    .price(39.00)
                    .stock(120)
                    .sku("APL-MSG")
                    .imageUrl("https://images.unsplash.com/photo-1628815113969-0487917c6f47?w=400&h=400&fit=crop")
                    .category(chargers)
                    .brand(apple)
                    .createdAt(twoMonthsAgo)
                    .build();
            productRepository.save(magSafe);

            // ==================== KEYBOARDS & MICE ====================

            // Logitech MX Master 3S
            Product mxMaster3s = Product.builder()
                    .name("Logitech MX Master 3S")
                    .description("8K DPI track on any surface sensor. Quiet Clicks 90% less noise. MagSpeed electromagnetic scrolling (1000 lines per second). USB-C quick charging. Connect up to 3 devices.")
                    .price(99.99)
                    .stock(0)
                    .sku("LOG-MXM3S")
                    .imageUrl("https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?w=400&h=400&fit=crop")
                    .category(keyboards)
                    .brand(logitech)
                    .createdAt(twoWeeksAgo)
                    .build();
            productRepository.save(mxMaster3s);
            addAttributeTypesToProduct(mxMaster3s, colorType, null);

            String[][] mouseVariants = {
                    {"black", null, "99.99", "25"},
                    {"white", null, "99.99", "18"},
                    {"space-gray", null, "99.99", "15"}
            };
            variantCount += createProductVariants(mxMaster3s, mouseVariants, "color", null);

            // Logitech MX Keys S
            Product mxKeysS = Product.builder()
                    .name("Logitech MX Keys S")
                    .description("Perfect stroke keys with smart backlighting. Smart Actions customize key functions. 10 day battery with backlighting, 5 months without. Easy-Switch connect to 3 devices.")
                    .price(109.99)
                    .stock(0)
                    .sku("LOG-MXKS")
                    .imageUrl("https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=400&h=400&fit=crop")
                    .category(keyboards)
                    .brand(logitech)
                    .createdAt(oneMonthAgo)
                    .build();
            productRepository.save(mxKeysS);
            addAttributeTypesToProduct(mxKeysS, colorType, null);

            String[][] keyboardVariants = {
                    {"black", null, "109.99", "20"},
                    {"white", null, "109.99", "14"}
            };
            variantCount += createProductVariants(mxKeysS, keyboardVariants, "color", null);

            // ==================== SMARTWATCHES ====================

            // Apple Watch Series 9
            Product appleWatch9 = Product.builder()
                    .name("Apple Watch Series 9")
                    .description("S9 SiP with 64-bit dual-core processor. Always-On Retina LTPO OLED display (2000 nits). Double Tap gesture. Blood oxygen and ECG. Crash Detection. 50m water resistant.")
                    .price(399.00)
                    .stock(0)
                    .sku("APL-AW9")
                    .imageUrl("https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=400&h=400&fit=crop")
                    .category(smartwatches)
                    .brand(apple)
                    .isFeatured(true)
                    .createdAt(oneWeekAgo)
                    .build();
            productRepository.save(appleWatch9);
            addAttributeTypesToProduct(appleWatch9, colorType, sizeType);

            String[][] watchVariants = {
                    {"black", "41mm", "399.00", "12"},
                    {"black", "45mm", "429.00", "10"},
                    {"gold", "41mm", "399.00", "14"},
                    {"gold", "45mm", "429.00", "11"},
                    {"silver", "41mm", "399.00", "9"},
                    {"silver", "45mm", "429.00", "8"},
                    {"pink", "41mm", "399.00", "7"},
                    {"pink", "45mm", "429.00", "5"},
                    {"red", "41mm", "399.00", "6"},
                    {"red", "45mm", "429.00", "4"}
            };
            variantCount += createWatchVariants(appleWatch9, watchVariants);

            // Samsung Galaxy Watch6 Classic
            Product galaxyWatch6 = Product.builder()
                    .name("Samsung Galaxy Watch6 Classic")
                    .description("Rotating bezel with Super AMOLED display. Exynos W930 processor. Advanced sleep tracking with Sleep Coaching. Body Composition analysis. 5ATM + IP68 water resistance.")
                    .price(399.99)
                    .compareAtPrice(449.99)
                    .stock(0)
                    .sku("SAM-GW6C")
                    .imageUrl("https://images.unsplash.com/photo-1579586337278-3befd40fd17a?w=400&h=400&fit=crop")
                    .category(smartwatches)
                    .brand(samsung)
                    .createdAt(twoWeeksAgo)
                    .build();
            productRepository.save(galaxyWatch6);
            addAttributeTypesToProduct(galaxyWatch6, colorType, null);

            String[][] gw6Variants = {
                    {"black", null, "399.99", "11"},
                    {"silver", null, "399.99", "9"}
            };
            variantCount += createProductVariants(galaxyWatch6, gw6Variants, "color", null);

            log.info("Products created: {} products with {} variants",
                    productRepository.count(), variantCount);
        }
    }

    private void addAttributeTypesToProduct(Product product, AttributeType... types) {
        int sortOrder = 0;
        for (AttributeType type : types) {
            if (type != null) {
                ProductAttributeType pat = ProductAttributeType.builder()
                        .product(product)
                        .attributeType(type)
                        .sortOrder(sortOrder++)
                        .build();
                productAttributeTypeRepository.save(pat);
            }
        }
    }

    private int createProductVariants(Product product, String[][] variantData, String attr1Type, String attr2Type) {
        int count = 0;
        for (String[] data : variantData) {
            String attr1Value = data[0];
            String attr2Value = data[1];
            double price = Double.parseDouble(data[2]);
            int stock = Integer.parseInt(data[3]);

            List<AttributeValue> attrs = new ArrayList<>();
            String nameParts = "";

            if (attr1Type != null && attr1Value != null) {
                AttributeValue av1 = getAttributeValue(attr1Type, attr1Value);
                if (av1 != null) {
                    attrs.add(av1);
                    nameParts = av1.getDisplayValue();
                }
            }

            if (attr2Type != null && attr2Value != null) {
                AttributeValue av2 = getAttributeValue(attr2Type, attr2Value);
                if (av2 != null) {
                    attrs.add(av2);
                    nameParts += (nameParts.isEmpty() ? "" : " / ") + av2.getDisplayValue();
                }
            }

            // Generate unique SKU - handle hyphenated color names
            String colorCode;
            if (attr1Value.contains("-")) {
                // For hyphenated names like "black-titanium", take 3 chars from first, 1 from second
                String[] parts = attr1Value.split("-");
                colorCode = (parts[0].substring(0, Math.min(3, parts[0].length())) +
                            parts[1].substring(0, Math.min(1, parts[1].length()))).toUpperCase();
            } else {
                colorCode = attr1Value.toUpperCase().substring(0, Math.min(4, attr1Value.length()));
            }
            String sku = product.getSku() + "-" + colorCode;
            if (attr2Value != null) {
                sku += "-" + attr2Value.toUpperCase().replace("GB", "").replace("TB", "T");
            }

            ProductVariant variant = ProductVariant.builder()
                    .product(product)
                    .sku(sku)
                    .name(nameParts)
                    .price(price)
                    .stock(stock)
                    .isActive(true)
                    .build();
            productVariantRepository.save(variant);

            // Add attribute values to variant
            for (AttributeValue av : attrs) {
                VariantAttributeValue vav = VariantAttributeValue.builder()
                        .variant(variant)
                        .attributeValue(av)
                        .build();
                variantAttributeValueRepository.save(vav);
            }
            count++;
        }
        return count;
    }

    private int createWatchVariants(Product product, String[][] variantData) {
        int count = 0;
        for (String[] data : variantData) {
            String colorValue = data[0];
            String sizeValue = data[1];
            double price = Double.parseDouble(data[2]);
            int stock = Integer.parseInt(data[3]);

            AttributeValue colorAttr = colorMap.get(colorValue);
            AttributeValue sizeAttr = sizeMap.get(sizeValue);

            if (colorAttr == null || sizeAttr == null) continue;

            String nameParts = colorAttr.getDisplayValue() + " / " + sizeAttr.getDisplayValue();
            String sku = product.getSku() + "-" + colorValue.toUpperCase().substring(0, 3) + "-" + sizeValue.replace("mm", "");

            ProductVariant variant = ProductVariant.builder()
                    .product(product)
                    .sku(sku)
                    .name(nameParts)
                    .price(price)
                    .stock(stock)
                    .isActive(true)
                    .build();
            productVariantRepository.save(variant);

            // Add color attribute
            VariantAttributeValue vavColor = VariantAttributeValue.builder()
                    .variant(variant)
                    .attributeValue(colorAttr)
                    .build();
            variantAttributeValueRepository.save(vavColor);

            // Add size attribute
            VariantAttributeValue vavSize = VariantAttributeValue.builder()
                    .variant(variant)
                    .attributeValue(sizeAttr)
                    .build();
            variantAttributeValueRepository.save(vavSize);

            count++;
        }
        return count;
    }

    private AttributeValue getAttributeValue(String type, String value) {
        if ("color".equals(type)) return colorMap.get(value);
        if ("storage".equals(type)) return storageMap.get(value);
        if ("size".equals(type)) return sizeMap.get(value);
        return null;
    }

    private void initializeShippingMethods() {
        if (shippingMethodRepository.count() == 0) {
            List<ShippingMethod> methods = List.of(
                    ShippingMethod.builder()
                            .name("Standard Shipping")
                            .description("Delivered within 5-7 business days")
                            .price(5.99)
                            .estimatedDaysMin(5)
                            .estimatedDaysMax(7)
                            .build(),
                    ShippingMethod.builder()
                            .name("Express Shipping")
                            .description("Delivered within 2-3 business days")
                            .price(12.99)
                            .estimatedDaysMin(2)
                            .estimatedDaysMax(3)
                            .build(),
                    ShippingMethod.builder()
                            .name("Next Day Delivery")
                            .description("Delivered next business day")
                            .price(24.99)
                            .estimatedDaysMin(1)
                            .estimatedDaysMax(1)
                            .build(),
                    ShippingMethod.builder()
                            .name("Free Shipping")
                            .description("Free shipping on orders over $50")
                            .price(0.0)
                            .estimatedDaysMin(7)
                            .estimatedDaysMax(10)
                            .build()
            );
            shippingMethodRepository.saveAll(methods);
            log.info("Shipping methods created: {} methods", methods.size());
        }
    }

    private void initializeCoupons() {
        if (couponRepository.count() == 0) {
            List<Coupon> coupons = List.of(
                    Coupon.builder()
                            .code("WELCOME10")
                            .description("10% off for new customers")
                            .type(CouponType.PERCENTAGE)
                            .value(10.0)
                            .maxUsesPerUser(1)
                            .build(),
                    Coupon.builder()
                            .code("SAVE20")
                            .description("$20 off orders over $100")
                            .type(CouponType.FIXED_AMOUNT)
                            .value(20.0)
                            .minOrderAmount(100.0)
                            .build(),
                    Coupon.builder()
                            .code("FREESHIP")
                            .description("Free shipping on any order")
                            .type(CouponType.FREE_SHIPPING)
                            .value(0.0)
                            .build(),
                    Coupon.builder()
                            .code("FLASH25")
                            .description("25% off - Flash sale!")
                            .type(CouponType.PERCENTAGE)
                            .value(25.0)
                            .maxDiscountAmount(50.0)
                            .validUntil(LocalDateTime.now().plusDays(7))
                            .maxUses(100)
                            .build()
            );
            couponRepository.saveAll(coupons);
            log.info("Coupons created: {} coupons", coupons.size());
        }
    }

    private void initializeBanners() {
        if (bannerRepository.count() == 0) {
            List<Banner> banners = List.of(
                    Banner.builder()
                            .title("iPhone 15 Pro Max")
                            .subtitle("Titanium. So strong. So light. So Pro.")
                            .backgroundColor("#1d1d1f")
                            .textColor("#FFFFFF")
                            .imageUrl("https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=800&h=400&fit=crop")
                            .linkType(BannerLinkType.PRODUCT)
                            .linkValue("1")
                            .sortOrder(1)
                            .build(),
                    Banner.builder()
                            .title("New Arrivals")
                            .subtitle("Check out the latest tech")
                            .backgroundColor("#16213e")
                            .textColor("#FFFFFF")
                            .imageUrl("https://images.unsplash.com/photo-1468495244123-6c6c332eeece?w=800&h=400&fit=crop")
                            .linkType(BannerLinkType.CATEGORY)
                            .linkValue("1")
                            .sortOrder(2)
                            .build(),
                    Banner.builder()
                            .title("Audio Collection")
                            .subtitle("Premium sound experience")
                            .backgroundColor("#0f3460")
                            .textColor("#FFFFFF")
                            .imageUrl("https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800&h=400&fit=crop")
                            .linkType(BannerLinkType.CATEGORY)
                            .linkValue("2")
                            .sortOrder(3)
                            .build()
            );
            bannerRepository.saveAll(banners);
            log.info("Banners created: {} banners", banners.size());
        }
    }
}
