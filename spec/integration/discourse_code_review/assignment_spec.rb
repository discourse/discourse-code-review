# frozen_string_literal: true

describe "Code review assignment" do
  def create_commit_post(**args)
    tag_names = args[:tags]

    create_post(**args).tap do |post|
      if tag_names.present?
        DiscourseTagging.tag_topic_by_names(post.topic, Discourse.system_user.guardian, tag_names)
        post.topic.reload
      end

      DiscourseCodeReview::CommitTopic.create!(topic_id: post.topic_id, sha: SecureRandom.hex(20))
    end
  end

  fab!(:signed_in_user) { Fabricate(:admin, refresh_auto_groups: true) }

  before do
    SiteSetting.code_review_enabled = true
    SiteSetting.tagging_enabled = true

    sign_in signed_in_user
  end

  it "assigns and unassigns topic on followup and approve" do
    skip if !defined?(TopicAssigner)

    SiteSetting.assign_enabled = true
    SiteSetting.code_review_auto_assign_on_followup = true
    SiteSetting.code_review_auto_unassign_on_approve = true
    SiteSetting.code_review_allow_self_approval = true

    default_allowed_group = Group.find_by(name: "staff")
    default_allowed_group.add(signed_in_user)

    author = Fabricate(:admin, refresh_auto_groups: true)
    default_allowed_group.add(author)
    commit =
      create_commit_post(
        raw: "this is a fake commit",
        user: author,
        tags: ["hi", SiteSetting.code_review_pending_tag],
      )

    post "/code-review/followup.json", params: { topic_id: commit.topic_id }
    expect(response.status).to eq(200)
    expect(TopicQuery.new(signed_in_user, assigned: author.username).list_latest.topics).to eq(
      [commit.topic],
    )

    post "/code-review/approve.json", params: { topic_id: commit.topic_id }
    expect(response.status).to eq(200)
    expect(TopicQuery.new(signed_in_user, assigned: author.username).list_latest.topics).to eq([])
  end
end
