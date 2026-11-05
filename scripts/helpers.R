# Teaching utilities: biallelic, haploid or homozygous diploid-coded genotypes.
read_barcode_vcf <- function(path) {
  lines <- readLines(path, warn = FALSE)
  lines <- lines[!grepl('^##', lines)]
  d <- read.delim(text = paste(lines, collapse = '\n'), check.names = FALSE,
                  stringsAsFactors = FALSE)
  stopifnot(all(c('#CHROM','POS','ID','REF','ALT','FORMAT') %in% names(d)))
  samples <- names(d)[-(1:9)]
  gt <- as.matrix(d[, samples, drop = FALSE]); gt <- sub(':.*$', '', gt)
  parse_gt <- function(z) {
    z <- gsub('\\|', '/', z)
    out <- rep(NA_real_, length(z))
    out[z %in% c('0', '0/0')] <- 0
    out[z %in% c('1', '1/1')] <- 1
    out
  }
  x <- matrix(parse_gt(as.vector(gt)), nrow = nrow(gt), dimnames = list(d$ID, samples))
  mixed <- sum(!is.na(gt) & !(gt %in% c('0','1','0/0','1/1','.','./.','.|.')))
  if (mixed) warning(mixed, ' unsupported/mixed genotype calls treated as missing')
  key <- paste(d[['#CHROM']], d$POS, d$ID, sep = ':')
  if (anyDuplicated(key)) stop('Duplicate marker keys in ', path)
  rownames(x) <- key
  list(x = t(x), variants = data.frame(key = key, chrom = d[['#CHROM']],
       pos = d$POS, id = d$ID, ref = d$REF, alt = d$ALT))
}
missingness <- function(x) list(sample = rowMeans(is.na(x)), snp = colMeans(is.na(x)))
filter_genotypes <- function(x, sample_max = 0.30, snp_max = 0.20) {
  x <- x[rowMeans(is.na(x)) <= sample_max, , drop = FALSE]
  x <- x[, colMeans(is.na(x)) <= snp_max, drop = FALSE]
  x <- x[, colSums(!is.na(x)) > 1, drop = FALSE]
  x
}
# Pairwise mismatch proportion; loci missing in either sample are excluded.
pairwise_mismatch <- function(x, min_overlap = 10) {
  n <- nrow(x); D <- matrix(0, n, n, dimnames = list(rownames(x), rownames(x)))
  O <- matrix(0L, n, n, dimnames = dimnames(D))
  for (i in seq_len(n)) for (j in i:n) {
    ok <- !is.na(x[i, ]) & !is.na(x[j, ])
    O[i,j] <- O[j,i] <- sum(ok)
    d <- if (sum(ok) >= min_overlap) mean(x[i,ok] != x[j,ok]) else NA_real_
    D[i,j] <- D[j,i] <- d
  }
  diag(D) <- 0
  list(distance = D, overlap = O)
}
# Restrict to allele-compatible markers, reversing 0/1 if REF and ALT are swapped.
harmonise_vcfs <- function(a, b) {
  common <- intersect(a$variants$key, b$variants$key)
  va <- a$variants[match(common, a$variants$key), ]
  vb <- b$variants[match(common, b$variants$key), ]
  same <- va$ref == vb$ref & va$alt == vb$alt
  flip <- va$ref == vb$alt & va$alt == vb$ref
  keep <- same | flip
  keys <- common[keep]
  xa <- a$x[, keys, drop = FALSE]; xb <- b$x[, keys, drop = FALSE]
  if (any(flip[keep])) xb[, flip[keep]] <- 1 - xb[, flip[keep]]
  if (length(intersect(rownames(xa), rownames(xb)))) stop('Duplicate sample names')
  list(x = rbind(xa, xb), compatible = length(keys), incompatible = sum(!keep),
       swapped = sum(flip[keep]), keys = keys)
}
make_pcoa <- function(D, meta, title) {
  if (anyNA(D)) stop('Insufficient shared SNPs for PCoA; review filtering')
  fit <- cmdscale(as.dist(D), k = 2, eig = TRUE, add = TRUE)
  coords <- as.data.frame(fit$points); names(coords) <- c('Axis1','Axis2')
  coords$sample <- rownames(coords)
  coords <- merge(coords, meta[, c('sample','country','site')], by = 'sample', sort = FALSE)
  ev <- pmax(fit$eig,0); pct <- round(100 * ev[1:2] / sum(ev), 1)
  ggplot2::ggplot(coords, ggplot2::aes(Axis1, Axis2, colour = country)) +
    ggplot2::geom_point(size = 2, alpha = .85) + ggplot2::theme_minimal() +
    ggplot2::labs(title = title, x = paste0('PCoA 1 (',pct[1],'%)'),
                  y = paste0('PCoA 2 (',pct[2],'%)'))
}
plot_nj <- function(D, meta, title) {
  if (anyNA(D)) stop('Insufficient shared SNPs for tree')
  tree <- ape::nj(as.dist(D))
  cols <- setNames(grDevices::hcl.colors(length(unique(meta$country)), 'Dark 3'),
                   sort(unique(meta$country)))
  tip_country <- meta$country[match(tree$tip.label, meta$sample)]
  ape::plot.phylo(tree, type = 'fan', show.tip.label = FALSE, edge.width = .7,
                  main = title, no.margin = FALSE)
  ape::tiplabels(pch = 16, col = cols[tip_country], cex = .65)
  legend('topleft', legend = names(cols), col = cols, pch = 16, cex = .7, bty = 'n')
  invisible(tree)
}
# Sample-size corrected diversity at each typed biallelic SNP.
site_diversity <- function(x, meta) {
  groups <- split(meta$sample, meta$site)
  do.call(rbind, lapply(names(groups), function(site) {
    z <- x[intersect(groups[[site]], rownames(x)), , drop = FALSE]
    n <- colSums(!is.na(z)); p <- colMeans(z, na.rm = TRUE)
    h <- 2*p*(1-p)*n/(n-1); h[n < 2] <- NA_real_
    data.frame(site = site, country = meta$country[match(groups[[site]][1], meta$sample)],
               pi_barcode = if (all(is.na(h))) NA_real_ else mean(h, na.rm = TRUE), n_samples = nrow(z),
               n_loci = sum(!is.na(h)))
  }))
}
# Lightweight schematic geography: coordinate grid + supplied sampling points.
# No external boundary files, geospatial libraries or online requests required.
plot_locations <- function(meta, title, colour_var = 'country') {
  ggplot2::ggplot(meta, ggplot2::aes(x = longitude, y = latitude,
                  colour = .data[[colour_var]])) +
    ggplot2::geom_point(size = 1.8, alpha = .75, position = ggplot2::position_jitter(width = .3, height = .3)) +
    ggplot2::coord_quickmap(xlim = c(-25,115), ylim = c(-30,30), expand = FALSE) +
    ggplot2::theme_minimal() + ggplot2::labs(title = title, x = 'Longitude', y = 'Latitude', colour = colour_var)
}
