CREATE TABLE IF NOT EXISTS `lcky_job_contracts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) NOT NULL,
  `poster_name` varchar(100) NOT NULL,
  `business_name` varchar(100) NOT NULL,
  `job_title` varchar(100) NOT NULL,
  `salary` int(11) NOT NULL,
  `salary_type` varchar(50) NOT NULL,
  `contact_number` varchar(50) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
);
