source('THZ_analysis.R')
# specifying the path name
path = paste0('./Dab.xlsx')
out_names = paste0('./result_Dab.csv')
data = multiplesheets(path)
names(data)
library(ggplot2)
library(ggsci)
result_df <- loop_over_data(data, keyword = "")
write.csv(result_df, file = out_names, row.names = FALSE)
merged_dt = result_df[,c("valley_min_dB_diff","sample")]
merged_dt$timepoint = rep(c(6,12,24),nrow(result_df)/3)
table(merged_dt$sample)
group = unique(merged_dt$sample)
for(i in 1:length(group)){
  merged_dt = rbind(merged_dt,c(0,group[i],0))
}
merged_dt$timepoint = factor(merged_dt$timepoint,levels=c(0,6,12,24))
merged_dt$valley_min_dB_diff = as.numeric(merged_dt$valley_min_dB_diff)
merged_dt$drug = factor(merged_dt$sample)

shapes = c(13,22,9,10,17,
           16,14,6,15,4,
           8,1,18,
           2,24,3,5,7,
           12,11,
           25,20,21,19,23)
colors = c('#5A64AA','#466491','#697DB9','#00A564','#5A64AA',
           "#C86E2D",'#DC143C','#6EB48C','#697DB9','#1996B4',
           '#FF7323','#1996B4','#A5781E',
           '#00A564','#1996B4','#B4558C','#B4558C','#698CC8',
           '#2D6441','#5A64AA',
           '#F02323','#B4558C','#B4558C','#1996B4','#DC143C')

library(ggplot2)
library(dplyr)
merged_dt$timepoint = as.numeric(merged_dt$timepoint)
order_shapes = c(rep(shapes,rep(3,25)),shapes)
order_shapes= shapes[merged_dt$drug]

# merged_dt$drug = factor(merged_dt$drug,levels = names(data))
p = ggplot(merged_dt, aes(x = timepoint, y = valley_min_dB_diff, color = drug)) +
  geom_line(size = 1.2, alpha = 0.9) +
  geom_point(size = 3, shape = order_shapes, fill = "white", stroke = 1.2) +
  scale_color_manual(values = colors) + 
  labs( #title = "Sample 1",
    x = "Timepoint",
    y = "valley_min_dB_diff",
    color = "Drug"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5, size = 16),
    axis.title = element_text(face = "bold"),
    legend.title = element_text(face = "bold"),
    legend.position = "top",
    panel.grid.minor = element_blank()
  )+guides(color = guide_legend(
    override.aes=list(shape = shapes))) + ylim(-2,35) +
  scale_x_continuous(breaks = seq(1, 4, by = 1), labels = c("0", "6", "12", "24"))

print(p)
ggsave("THZ_timecourse.pdf", plot = p, width = 10, height = 7)