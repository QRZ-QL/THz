library(readxl)    
multiplesheets <- function(fname) {
  # getting info about all excel sheets
  sheets <- readxl::excel_sheets(fname)
  tibble <- lapply(sheets, function(x) readxl::read_excel(fname, sheet = x))
  data_frame <- lapply(tibble, as.data.frame)
  
  # assigning names to data frames
  names(data_frame) <- sheets
  
  # print data frame
  print(data_frame)
}

extract_features <- function(s11, freq) {
  idx_min <- which.min(s11)
  min_dB <- s11[idx_min]
  freq_at_min <- freq[idx_min]
  
  find_peaks <- function(x) which(diff(sign(diff(x))) == -2) + 1
  peaks <- find_peaks(s11)
  
  left_peak <- if (any(peaks < idx_min)) max(peaks[peaks < idx_min]) else 1
  right_peak <- if (any(peaks > idx_min)) min(peaks[peaks > idx_min]) else length(s11)
  
  valley_region <- s11[left_peak:right_peak]
  freqs_region <- freq[left_peak:right_peak]
  area <- sum(abs(valley_region)) * mean(diff(freqs_region))
  slope_left <- (s11[idx_min] - s11[left_peak]) / (freq[idx_min] - freq[left_peak])
  slope_right <- (s11[right_peak] - s11[idx_min]) / (freq[right_peak] - freq[idx_min])
  
  mean_dB <- mean(s11)
  std_dB <- sd(s11)
  
  find_valleys <- function(x) which(diff(sign(diff(x))) == 2) + 1
  valleys <- find_valleys(s11)
  
  secondary_valleys <- valleys[valleys != idx_min]
  
  if (length(secondary_valleys) >= 1) {
    idx_2nd_min <- secondary_valleys[which.min(s11[secondary_valleys])]
    second_min_dB <- s11[idx_2nd_min]
    freq_at_2nd_min <- freq[idx_2nd_min]
    delta_min <- second_min_dB - min_dB
    delta_freq <- abs(freq_at_min - freq_at_2nd_min)
    
    left2 <- if (any(peaks < idx_2nd_min)) max(peaks[peaks < idx_2nd_min]) else 1
    right2 <- if (any(peaks > idx_2nd_min)) min(peaks[peaks > idx_2nd_min]) else length(s11)
    second_valley_bounds <- c(left2, right2)
  } else {
    second_min_dB <- NA
    freq_at_2nd_min <- NA
    delta_min <- NA
    delta_freq <- NA
    second_valley_bounds <- c(1, 1)  
  }
  
  return(list(
    features = c(min_dB, freq_at_min, area, slope_left, slope_right,
                 mean_dB, std_dB, second_min_dB, freq_at_2nd_min, delta_min, delta_freq),
    valley_bounds = c(left_peak, right_peak),
    second_valley_bounds = second_valley_bounds,
    idx_min = idx_min
  ))
}

compute_pairwise_diff <- function(df) {
  df = df[df$`Freq(Hz)`< 1e9*60,]
  freq <- df[[1]] / 1e9
  res_list <- list()
  
  for (i in 3:ncol(df)) {
    before <- df[[2]]
    after <- df[[i]]
    diff_curve <- after - before
    area_diff <- sum(abs(diff_curve)) * mean(diff(freq))
    
    before_feat <- extract_features(before, freq)
    after_feat <- extract_features(after, freq)
    
    feat_before <- before_feat$features
    feat_after <- after_feat$features
    feat_diff <- feat_after - feat_before
    
    lb <- before_feat$valley_bounds[1]
    rb <- before_feat$valley_bounds[2]
    
    after_valley_region <- after[lb:rb]
    after_freq_region <- freq[lb:rb]
    
    valley_min_dB_after <- min(after_valley_region)
    valley_area_after <- sum(abs(after_valley_region)) * mean(diff(after_freq_region))
    slope_left_after <- (after[which.min(after_valley_region)] - after[lb]) / 
      (after_freq_region[which.min(after_valley_region)] - after_freq_region[1])
    
    before_valley_region <- before[lb:rb]
    before_freq_region <- freq[lb:rb]
    valley_min_dB_before <- min(before_valley_region)
    valley_area_before <- sum(abs(before_valley_region)) * mean(diff(before_freq_region))
    slope_left_before <- (before[which.min(before_valley_region)] - before[lb]) / 
      (before_freq_region[which.min(before_valley_region)] - before_freq_region[1])
    
    valley_min_dB_diff <- valley_min_dB_after - valley_min_dB_before
    valley_area_diff2 <- valley_area_after - valley_area_before
    valley_slope_left_diff <- slope_left_after - slope_left_before
    
    lb2 <- before_feat$second_valley_bounds[1]
    rb2 <- before_feat$second_valley_bounds[2]
    
    before_second_valley <- before[lb2:rb2]
    after_second_valley <- after[lb2:rb2]
    
    second_valley_min_before <- min(before_second_valley)
    second_valley_min_after <- min(after_second_valley)
    second_valley_min_dB_diff <- second_valley_min_after - second_valley_min_before
    
    res <- c(drug_index = i - 1,
             area_diff = area_diff,
             feat_diff,
             valley_min_dB_diff = valley_min_dB_diff,
             valley_area_diff2 = valley_area_diff2,
             valley_slope_left_diff = valley_slope_left_diff,
             second_valley_min_dB_diff = second_valley_min_dB_diff)
    
    res_list[[i - 1]] <- res
  }
  
  mat <- do.call(rbind, res_list)
  colnames(mat) <- c("drug_index", "area_diff", "min_dB_diff", "freq_at_min_diff", "valley_area_diff", 
                     "slope_left_diff", "slope_right_diff", "mean_dB_diff", "std_Diff", 
                     "second_min_dB_diff", "freq_at_2nd_min_diff", "delta_min_diff", "delta_freq_diff",
                     "valley_min_dB_diff", "valley_area_diff2", "valley_slope_left_diff",
                     "second_valley_min_dB_diff") 
  return(as.data.frame(mat))
}

loop_over_data <- function(data,keyword) {
  name_filter <- grep(keyword, names(data), value = TRUE)
  
  all_results <- lapply(name_filter, function(name) {
    df <- data[[name]]
    colname <- colnames(df)
    df = na.omit(df)
    df <- apply(df,2,FUN = function(x) {as.numeric(x)})
    colnames(df) = colname
    df <- as.data.frame(df)
    res <- compute_pairwise_diff(df)
    res$sample <- name
    return(res)
  })
  
  final_df <- do.call(rbind, all_results)
  rownames(final_df) <- NULL
  return(final_df)
}
