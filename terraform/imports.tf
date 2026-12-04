import {
  to = aws_glue_job.bronze
  id = "aldgate-bronze"
}

import {
  to = aws_glue_job.silver
  id = "aldgate-silver"
}

import {
  to = aws_glue_job.gold
  id = "aldgate-gold-nb"
}
