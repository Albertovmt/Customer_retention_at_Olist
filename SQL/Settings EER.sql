-- MySQL Workbench Synchronization
-- Generated: 2026-06-03 12:35
-- Model: New Model
-- Version: 1.0
-- Project: Name of the project
-- Author: Alberto Marqués Cabedo

SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

ALTER TABLE `Brazilian_Ecommerce`.`customers` 
CHANGE COLUMN `customer_id` `customer_id` VARCHAR(50) NOT NULL ,
ADD PRIMARY KEY (`customer_id`),
ADD INDEX `fk_customers_geolocation1_idx` (`customer_zip_code_prefix` ASC) VISIBLE;
;

ALTER TABLE `Brazilian_Ecommerce`.`geolocation` 
CHANGE COLUMN `geolocation_zip_code_prefix` `geolocation_zip_code_prefix` INT(11) NOT NULL ,
ADD PRIMARY KEY (`geolocation_zip_code_prefix`);
;

ALTER TABLE `Brazilian_Ecommerce`.`items` 
ADD INDEX `fk_items_sellers1_idx` (`seller_id` ASC) VISIBLE,
ADD INDEX `fk_items_orders1_idx` (`order_id` ASC) VISIBLE,
ADD INDEX `fk_items_products1_idx` (`product_id` ASC) VISIBLE;
;

ALTER TABLE `Brazilian_Ecommerce`.`orders` 
CHANGE COLUMN `order_id` `order_id` VARCHAR(50) NOT NULL ,
ADD PRIMARY KEY (`order_id`),
ADD INDEX `fk_orders_customers_idx` (`customer_id` ASC) VISIBLE;
;

ALTER TABLE `Brazilian_Ecommerce`.`payments` 
ADD INDEX `fk_payments_orders1_idx` (`order_id` ASC) VISIBLE;
;

ALTER TABLE `Brazilian_Ecommerce`.`products` 
CHANGE COLUMN `product_id` `product_id` VARCHAR(50) NOT NULL ,
ADD PRIMARY KEY (`product_id`);
;

ALTER TABLE `Brazilian_Ecommerce`.`reviews` 
CHANGE COLUMN `review_id` `review_id` VARCHAR(50) NOT NULL ,
CHANGE COLUMN `order_id` `order_id` VARCHAR(50) NOT NULL ,
ADD PRIMARY KEY (`review_id`, `order_id`),
ADD INDEX `fk_reviews_orders1_idx` (`order_id` ASC) VISIBLE;
;

ALTER TABLE `Brazilian_Ecommerce`.`sellers` 
CHANGE COLUMN `seller_id` `seller_id` VARCHAR(50) NOT NULL ,
ADD PRIMARY KEY (`seller_id`),
ADD INDEX `fk_sellers_geolocation1_idx` (`seller_zip_code_prefix` ASC) VISIBLE;
;

ALTER TABLE `Brazilian_Ecommerce`.`customers` 
ADD CONSTRAINT `fk_customers_geolocation1`
  FOREIGN KEY (`customer_zip_code_prefix`)
  REFERENCES `Brazilian_Ecommerce`.`geolocation` (`geolocation_zip_code_prefix`)
  ON DELETE NO ACTION
  ON UPDATE NO ACTION;

ALTER TABLE `Brazilian_Ecommerce`.`items` 
ADD CONSTRAINT `fk_items_sellers1`
  FOREIGN KEY (`seller_id`)
  REFERENCES `Brazilian_Ecommerce`.`sellers` (`seller_id`)
  ON DELETE NO ACTION
  ON UPDATE NO ACTION,
ADD CONSTRAINT `fk_items_orders1`
  FOREIGN KEY (`order_id`)
  REFERENCES `Brazilian_Ecommerce`.`orders` (`order_id`)
  ON DELETE NO ACTION
  ON UPDATE NO ACTION,
ADD CONSTRAINT `fk_items_products1`
  FOREIGN KEY (`product_id`)
  REFERENCES `Brazilian_Ecommerce`.`products` (`product_id`)
  ON DELETE NO ACTION
  ON UPDATE NO ACTION;

ALTER TABLE `Brazilian_Ecommerce`.`orders` 
ADD CONSTRAINT `fk_orders_customers`
  FOREIGN KEY (`customer_id`)
  REFERENCES `Brazilian_Ecommerce`.`customers` (`customer_id`)
  ON DELETE NO ACTION
  ON UPDATE NO ACTION;

ALTER TABLE `Brazilian_Ecommerce`.`payments` 
ADD CONSTRAINT `fk_payments_orders1`
  FOREIGN KEY (`order_id`)
  REFERENCES `Brazilian_Ecommerce`.`orders` (`order_id`)
  ON DELETE NO ACTION
  ON UPDATE NO ACTION;

ALTER TABLE `Brazilian_Ecommerce`.`reviews` 
ADD CONSTRAINT `fk_reviews_orders1`
  FOREIGN KEY (`order_id`)
  REFERENCES `Brazilian_Ecommerce`.`orders` (`order_id`)
  ON DELETE NO ACTION
  ON UPDATE NO ACTION;

ALTER TABLE `Brazilian_Ecommerce`.`sellers` 
ADD CONSTRAINT `fk_sellers_geolocation1`
  FOREIGN KEY (`seller_zip_code_prefix`)
  REFERENCES `Brazilian_Ecommerce`.`geolocation` (`geolocation_zip_code_prefix`)
  ON DELETE NO ACTION
  ON UPDATE NO ACTION;


SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;
