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
<h2>Conference Papers</h2>
  <ul>{% if featured_publication.category == "conferences" %}
    {% assign post = featured_publication %}
    {% include archive-single-cv.html %}
  {% endif %}
  {% for post in publications_by_date %}
    {% unless post.category == "conferences" %}{% continue %}{% endunless %}
    {% if post.id == featured_publication.id %}{% continue %}{% endif %}
    {% include archive-single-cv.html %}
  {% endfor %}</ul>

<h2>Journal Articles</h2>
  <ul>{% for post in publications_by_date %}
    {% if post.category == "manuscripts" %}
      {% include archive-single-cv.html %}
    {% endif %}
  {% endfor %}</ul>
  
