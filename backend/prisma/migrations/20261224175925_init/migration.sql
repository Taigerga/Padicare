-- CreateTable
CREATE TABLE `User` (
    `id` VARCHAR(191) NOT NULL,
    `email` VARCHAR(191) NOT NULL,
    `passwordHash` VARCHAR(191) NOT NULL,
    `name` VARCHAR(191) NULL,
    `role` ENUM('USER', 'ADMIN') NOT NULL DEFAULT 'USER',
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    UNIQUE INDEX `User_email_key`(`email`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `RefreshToken` (
    `id` VARCHAR(191) NOT NULL,
    `userId` VARCHAR(191) NOT NULL,
    `tokenHash` VARCHAR(191) NOT NULL,
    `expiresAt` DATETIME(3) NOT NULL,
    `revokedAt` DATETIME(3) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `RefreshToken_userId_idx`(`userId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Scan` (
    `id` VARCHAR(191) NOT NULL,
    `userId` VARCHAR(191) NOT NULL,
    `clientScanId` VARCHAR(191) NOT NULL,
    `imagePath` VARCHAR(191) NULL,
    `source` ENUM('camera', 'gallery', 'camera_live') NOT NULL,
    `top1Index` INTEGER NOT NULL,
    `top1Id` VARCHAR(191) NOT NULL,
    `top1NameId` VARCHAR(191) NOT NULL,
    `top1NameEn` VARCHAR(191) NOT NULL,
    `confidence` DOUBLE NOT NULL,
    `energy` DOUBLE NOT NULL,
    `status` VARCHAR(191) NOT NULL,
    `top3Json` TEXT NOT NULL,
    `modelVersion` VARCHAR(191) NOT NULL,
    `backend` VARCHAR(191) NOT NULL,
    `inferenceMs` DOUBLE NOT NULL,
    `preprocessMs` DOUBLE NOT NULL,
    `totalMs` DOUBLE NOT NULL,
    `sourceWidth` INTEGER NOT NULL,
    `sourceHeight` INTEGER NOT NULL,
    `consentUpload` BOOLEAN NOT NULL DEFAULT false,
    `syncStatus` ENUM('pending_sync', 'synced') NOT NULL DEFAULT 'synced',
    `scannedAt` DATETIME(3) NOT NULL,
    `deletedAt` DATETIME(3) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    INDEX `Scan_userId_scannedAt_idx`(`userId`, `scannedAt`),
    UNIQUE INDEX `Scan_userId_clientScanId_key`(`userId`, `clientScanId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `ModelRelease` (
    `id` VARCHAR(191) NOT NULL,
    `version` VARCHAR(191) NOT NULL,
    `ptePath` VARCHAR(191) NOT NULL,
    `sha256` VARCHAR(191) NOT NULL,
    `sizeBytes` INTEGER NOT NULL,
    `backend` VARCHAR(191) NOT NULL,
    `inputShapeJson` TEXT NOT NULL,
    `metadataJson` TEXT NULL,
    `isActive` BOOLEAN NOT NULL DEFAULT false,
    `releaseNotes` TEXT NULL,
    `minAppVersion` VARCHAR(191) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    UNIQUE INDEX `ModelRelease_version_key`(`version`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- AddForeignKey
ALTER TABLE `RefreshToken` ADD CONSTRAINT `RefreshToken_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `User`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Scan` ADD CONSTRAINT `Scan_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `User`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;
