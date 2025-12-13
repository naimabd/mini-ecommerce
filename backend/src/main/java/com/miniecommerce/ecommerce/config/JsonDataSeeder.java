package com.miniecommerce.ecommerce.config;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.miniecommerce.ecommerce.model.*;
import com.miniecommerce.ecommerce.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.IOException;
import java.io.InputStream;
import java.time.LocalDateTime;
import java.util.*;

@Service
@RequiredArgsConstructor
@Slf4j
public class JsonDataSeeder {

    private final BrandRepository brandRepository;
    private final CategoryRepository categoryRepository;
    private final AttributeTypeRepository attributeTypeRepository;
    private final AttributeValueRepository attributeValueRepository;
    private final ProductRepository productRepository;
    private final ProductVariantRepository productVariantRepository;
    private final ProductAttributeTypeRepository productAttributeTypeRepository;
    private final VariantAttributeValueRepository variantAttributeValueRepository;

    private final ObjectMapper objectMapper;

    // Caches for quick lookup
    private Map<String, Brand> brandCache = new HashMap<>();
    private Map<String, Category> categoryCache = new HashMap<>();
    private Map<String, AttributeType> attributeTypeCache = new HashMap<>();
    private Map<String, Map<String, AttributeValue>> attributeValueCache = new HashMap<>();

    @Transactional
    public void seedFromJson() {
        try {
            ClassPathResource resource = new ClassPathResource("seed-data.json");
            InputStream inputStream = resource.getInputStream();
            JsonNode root = objectMapper.readTree(inputStream);

            seedBrands(root.get("brands"));
            seedCategories(root.get("categories"));
            seedAttributes(root.get("attributes"));
            seedProducts(root.get("products"));

            log.info("JSON data seeding completed successfully");
        } catch (IOException e) {
            log.error("Failed to read seed-data.json", e);
        }
    }

    private void seedBrands(JsonNode brandsNode) {
        if (brandsNode == null || brandRepository.count() > 0) {
            // Load existing brands into cache
            brandRepository.findAll().forEach(b -> brandCache.put(b.getName().toLowerCase(), b));
            return;
        }

        int count = 0;
        for (JsonNode brandNode : brandsNode) {
            String name = brandNode.get("name").asText();
            String logoUrl = brandNode.has("logoUrl") ? brandNode.get("logoUrl").asText() : null;

            Brand brand = Brand.builder()
                    .name(name)
                    .logoUrl(logoUrl)
                    .build();
            brand = brandRepository.save(brand);
            brandCache.put(name.toLowerCase(), brand);
            count++;
        }
        log.info("Seeded {} brands", count);
    }

    private void seedCategories(JsonNode categoriesNode) {
        if (categoriesNode == null || categoryRepository.count() > 0) {
            // Load existing categories into cache
            categoryRepository.findAll().forEach(c -> categoryCache.put(c.getName().toLowerCase(), c));
            return;
        }

        int count = 0;
        int sortOrder = 1;
        for (JsonNode catNode : categoriesNode) {
            String name = catNode.get("name").asText();
            String imageUrl = catNode.has("imageUrl") ? catNode.get("imageUrl").asText() : null;

            Category category = Category.builder()
                    .name(name)
                    .description(name + " collection")
                    .imageUrl(imageUrl)
                    .sortOrder(sortOrder++)
                    .build();
            category = categoryRepository.save(category);
            categoryCache.put(name.toLowerCase(), category);
            count++;
        }
        log.info("Seeded {} categories", count);
    }

    private void seedAttributes(JsonNode attributesNode) {
        if (attributesNode == null || attributeTypeRepository.count() > 0) {
            // Load existing into cache
            attributeTypeRepository.findAll().forEach(at -> {
                attributeTypeCache.put(at.getName().toLowerCase(), at);
                attributeValueCache.put(at.getName().toLowerCase(), new HashMap<>());
            });
            attributeValueRepository.findAll().forEach(av -> {
                String typeName = av.getAttributeType().getName().toLowerCase();
                if (attributeValueCache.containsKey(typeName)) {
                    attributeValueCache.get(typeName).put(av.getValue().toLowerCase(), av);
                }
            });
            return;
        }

        int typeCount = 0;
        int valueCount = 0;
        int sortOrder = 1;

        for (JsonNode attrNode : attributesNode) {
            String name = attrNode.get("name").asText();
            JsonNode valuesNode = attrNode.get("values");

            AttributeType attrType = AttributeType.builder()
                    .name(name.toLowerCase().replace(" ", "-"))
                    .displayName(name)
                    .sortOrder(sortOrder++)
                    .build();
            attrType = attributeTypeRepository.save(attrType);
            attributeTypeCache.put(attrType.getName().toLowerCase(), attrType);
            attributeValueCache.put(attrType.getName().toLowerCase(), new HashMap<>());
            typeCount++;

            int valSortOrder = 1;
            for (JsonNode valNode : valuesNode) {
                String value = valNode.asText();
                String colorCode = getColorCode(value);

                AttributeValue attrValue = AttributeValue.builder()
                        .attributeType(attrType)
                        .value(value.toLowerCase().replace(" ", "-"))
                        .displayValue(value)
                        .colorCode(colorCode)
                        .sortOrder(valSortOrder++)
                        .build();
                attrValue = attributeValueRepository.save(attrValue);
                attributeValueCache.get(attrType.getName().toLowerCase())
                        .put(attrValue.getValue().toLowerCase(), attrValue);
                valueCount++;
            }
        }
        log.info("Seeded {} attribute types with {} values", typeCount, valueCount);
    }

    private String getColorCode(String colorName) {
        Map<String, String> colorCodes = Map.ofEntries(
                Map.entry("black", "#000000"),
                Map.entry("white", "#FFFFFF"),
                Map.entry("navy", "#000080"),
                Map.entry("gray", "#808080"),
                Map.entry("grey", "#808080"),
                Map.entry("red", "#FF0000"),
                Map.entry("blue", "#0000FF"),
                Map.entry("green", "#008000"),
                Map.entry("beige", "#F5F5DC"),
                Map.entry("brown", "#8B4513"),
                Map.entry("pink", "#FFC0CB"),
                Map.entry("orange", "#FFA500"),
                Map.entry("yellow", "#FFFF00"),
                Map.entry("purple", "#800080"),
                Map.entry("olive", "#808000"),
                Map.entry("maroon", "#800000"),
                Map.entry("teal", "#008080"),
                Map.entry("silver", "#C0C0C0"),
                Map.entry("gold", "#FFD700")
        );
        return colorCodes.get(colorName.toLowerCase());
    }

    private void seedProducts(JsonNode productsNode) {
        if (productsNode == null || productRepository.count() > 0) {
            return;
        }

        // Ensure caches are populated
        if (brandCache.isEmpty()) {
            brandRepository.findAll().forEach(b -> brandCache.put(b.getName().toLowerCase(), b));
        }
        if (categoryCache.isEmpty()) {
            categoryRepository.findAll().forEach(c -> categoryCache.put(c.getName().toLowerCase(), c));
        }
        if (attributeTypeCache.isEmpty()) {
            attributeTypeRepository.findAll().forEach(at -> {
                attributeTypeCache.put(at.getName().toLowerCase(), at);
                attributeValueCache.put(at.getName().toLowerCase(), new HashMap<>());
            });
            attributeValueRepository.findAll().forEach(av -> {
                String typeName = av.getAttributeType().getName().toLowerCase();
                if (attributeValueCache.containsKey(typeName)) {
                    attributeValueCache.get(typeName).put(av.getValue().toLowerCase(), av);
                }
            });
        }

        int productCount = 0;
        int variantCount = 0;
        LocalDateTime now = LocalDateTime.now();
        Random random = new Random();

        for (JsonNode prodNode : productsNode) {
            String name = prodNode.get("name").asText();
            String description = prodNode.has("description") ? prodNode.get("description").asText() : "";
            double price = prodNode.get("price").asDouble();
            int stock = prodNode.has("stock") ? prodNode.get("stock").asInt() : 0;
            String imageUrl = prodNode.has("imageUrl") ? prodNode.get("imageUrl").asText() : null;
            String brandName = prodNode.has("brandName") ? prodNode.get("brandName").asText() : null;
            String categoryName = prodNode.has("categoryName") ? prodNode.get("categoryName").asText() : null;

            Brand brand = brandName != null ? brandCache.get(brandName.toLowerCase()) : null;
            Category category = categoryName != null ? categoryCache.get(categoryName.toLowerCase()) : null;

            if (brand == null || category == null) {
                log.warn("Skipping product '{}': brand='{}' or category='{}' not found", name, brandName, categoryName);
                continue;
            }

            // Generate SKU from brand and product name
            String sku = generateSku(brandName, name);

            // Random created date within last 60 days
            LocalDateTime createdAt = now.minusDays(random.nextInt(60));

            Product product = Product.builder()
                    .name(name)
                    .description(description)
                    .price(price)
                    .stock(stock)
                    .sku(sku)
                    .imageUrl(cleanImageUrl(imageUrl))
                    .brand(brand)
                    .category(category)
                    .isFeatured(random.nextDouble() < 0.1) // 10% chance to be featured
                    .createdAt(createdAt)
                    .build();
            product = productRepository.save(product);
            productCount++;

            // Process variants
            JsonNode variantsNode = prodNode.get("variants");
            if (variantsNode != null && variantsNode.isArray() && variantsNode.size() > 0) {
                Set<String> usedAttributeTypes = new HashSet<>();

                // First pass: identify attribute types used
                for (JsonNode varNode : variantsNode) {
                    JsonNode attrsNode = varNode.get("attributes");
                    if (attrsNode != null) {
                        attrsNode.fieldNames().forEachRemaining(usedAttributeTypes::add);
                    }
                }

                // Add attribute types to product
                for (String attrTypeName : usedAttributeTypes) {
                    AttributeType attrType = findAttributeType(attrTypeName);
                    if (attrType != null) {
                        ProductAttributeType pat = ProductAttributeType.builder()
                                .product(product)
                                .attributeType(attrType)
                                .sortOrder(0)
                                .build();
                        productAttributeTypeRepository.save(pat);
                    }
                }

                // Create variants
                for (JsonNode varNode : variantsNode) {
                    String varSku = varNode.has("sku") ? varNode.get("sku").asText() : sku + "-V" + variantCount;
                    double varPrice = varNode.has("price") ? varNode.get("price").asDouble() : price;
                    int varStock = varNode.has("stock") ? varNode.get("stock").asInt() : 10;

                    List<AttributeValue> variantAttrs = new ArrayList<>();
                    StringBuilder variantName = new StringBuilder();

                    JsonNode attrsNode = varNode.get("attributes");
                    if (attrsNode != null) {
                        Iterator<Map.Entry<String, JsonNode>> fields = attrsNode.fields();
                        while (fields.hasNext()) {
                            Map.Entry<String, JsonNode> entry = fields.next();
                            String attrTypeName = entry.getKey();
                            String attrValue = entry.getValue().asText();

                            AttributeValue av = findAttributeValue(attrTypeName, attrValue);
                            if (av != null) {
                                variantAttrs.add(av);
                                if (variantName.length() > 0) variantName.append(" / ");
                                variantName.append(av.getDisplayValue());
                            }
                        }
                    }

                    ProductVariant variant = ProductVariant.builder()
                            .product(product)
                            .sku(varSku)
                            .name(variantName.toString())
                            .price(varPrice)
                            .stock(varStock)
                            .isActive(true)
                            .build();
                    variant = productVariantRepository.save(variant);

                    for (AttributeValue av : variantAttrs) {
                        VariantAttributeValue vav = VariantAttributeValue.builder()
                                .variant(variant)
                                .attributeValue(av)
                                .build();
                        variantAttributeValueRepository.save(vav);
                    }
                    variantCount++;
                }
            }
        }
        log.info("Seeded {} products with {} variants", productCount, variantCount);
    }

    private int skuCounter = 1;

    private String generateSku(String brandName, String productName) {
        String brandCode = brandName.replaceAll("[^A-Za-z]", "").toUpperCase();
        if (brandCode.length() > 3) brandCode = brandCode.substring(0, 3);

        String[] words = productName.split("\\s+");
        StringBuilder prodCode = new StringBuilder();
        for (String word : words) {
            if (word.length() > 0 && Character.isLetter(word.charAt(0))) {
                prodCode.append(Character.toUpperCase(word.charAt(0)));
                if (prodCode.length() >= 3) break;
            }
        }

        // Add counter to ensure uniqueness
        return brandCode + "-" + prodCode.toString() + "-" + String.format("%04d", skuCounter++);
    }

    private String cleanImageUrl(String url) {
        if (url == null) return null;
        // Remove any query parameters that might cause issues
        if (url.contains("&variant=") || url.contains("?base")) {
            int idx = url.indexOf("?");
            if (idx > 0) url = url.substring(0, idx);
            idx = url.indexOf("&");
            if (idx > 0) url = url.substring(0, idx);
        }
        // Add proper Unsplash parameters
        if (url.contains("unsplash.com") && !url.contains("w=")) {
            url = url + "?w=400&h=400&fit=crop";
        }
        return url;
    }

    private AttributeType findAttributeType(String name) {
        // Try direct match
        String key = name.toLowerCase().replace(" ", "-");
        if (attributeTypeCache.containsKey(key)) {
            return attributeTypeCache.get(key);
        }
        // Try without hyphen
        key = name.toLowerCase().replace(" ", "");
        for (String k : attributeTypeCache.keySet()) {
            if (k.replace("-", "").equals(key)) {
                return attributeTypeCache.get(k);
            }
        }
        return null;
    }

    private AttributeValue findAttributeValue(String typeName, String value) {
        AttributeType type = findAttributeType(typeName);
        if (type == null) return null;

        String typeKey = type.getName().toLowerCase();
        Map<String, AttributeValue> values = attributeValueCache.get(typeKey);
        if (values == null) return null;

        String valueKey = value.toLowerCase().replace(" ", "-");
        if (values.containsKey(valueKey)) {
            return values.get(valueKey);
        }
        // Try without hyphen
        for (String k : values.keySet()) {
            if (k.replace("-", "").equals(valueKey.replace("-", ""))) {
                return values.get(k);
            }
        }
        return null;
    }
}
