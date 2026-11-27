---
layout: archive
title: "CV"
permalink: /cv/
author_profile: true
redirect_from:
  - /resume
---

{% include base_path %}

Education
======
* Ph.D in Computer Science and Engineering, Hong Kong University of Science and Technology, 2019.09 - 2024.01
* B.S. in Mechatronics Engineering, Zhejiang University, 2015.09 - 2019.06



Publications
======
{% include publication-order.html %}
  <ul>{% if featured_publication %}
    {% assign post = featured_publication %}
    {% include archive-single-cv.html %}
  {% endif %}
  {% for post in publications_by_date %}
    {% if post.id == featured_publication.id %}{% continue %}{% endif %}
    {% include archive-single-cv.html %}
  {% endfor %}</ul>
  
